"""Click, drag and cancel a real Slurp selector in a private Labwc session."""
import argparse
import os
import subprocess
import tempfile
import time
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument('--labwc-root', required=True, type=Path)
parser.add_argument('--render-node', default='/dev/dri/renderD128')
args = parser.parse_args()
protocol = Path(__file__).parent / 'protocols/wlr-virtual-pointer-unstable-v1.xml'
with tempfile.TemporaryDirectory(prefix='smart-select-') as d:
    root=Path(d); runtime=root/'run'; runtime.mkdir(mode=0o700)
    xml = protocol
    subprocess.run(['wayland-scanner','client-header',str(xml),str(root/'virtual.h')],check=True)
    subprocess.run(['wayland-scanner','private-code',str(xml),str(root/'virtual.c')],check=True)
    (root/'pointer.c').write_text(r'''#include <wayland-client.h>
#include <linux/input-event-codes.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "virtual.h"
static struct zwlr_virtual_pointer_manager_v1 *manager;
static void global(void *d, struct wl_registry *r, uint32_t id, const char *name, uint32_t version) {
 (void)d; (void)version; if (!strcmp(name, zwlr_virtual_pointer_manager_v1_interface.name)) manager=wl_registry_bind(r,id,&zwlr_virtual_pointer_manager_v1_interface,1);
}
static void remove_global(void *d,struct wl_registry *r,uint32_t id) {(void)d;(void)r;(void)id;}
static const struct wl_registry_listener listener={.global=global,.global_remove=remove_global};
int main(int argc,char **argv) {
 if(argc!=5) return 4; struct wl_display *d=wl_display_connect(NULL); if(!d) return 2;
 struct wl_registry *r=wl_display_get_registry(d); wl_registry_add_listener(r,&listener,NULL); wl_display_roundtrip(d); if(!manager) return 3;
 struct zwlr_virtual_pointer_v1 *p=zwlr_virtual_pointer_manager_v1_create_virtual_pointer(manager,NULL);
 zwlr_virtual_pointer_v1_motion_absolute(p,1,atoi(argv[1]),atoi(argv[2]),1280,720); zwlr_virtual_pointer_v1_frame(p); wl_display_flush(d); usleep(150000);
 zwlr_virtual_pointer_v1_button(p,2,BTN_LEFT,WL_POINTER_BUTTON_STATE_PRESSED); zwlr_virtual_pointer_v1_frame(p); wl_display_flush(d); usleep(100000);
 if(strcmp(argv[1],argv[3]) || strcmp(argv[2],argv[4])) { zwlr_virtual_pointer_v1_motion_absolute(p,3,atoi(argv[3]),atoi(argv[4]),1280,720); zwlr_virtual_pointer_v1_frame(p); wl_display_flush(d); usleep(100000); }
 zwlr_virtual_pointer_v1_button(p,4,BTN_LEFT,WL_POINTER_BUTTON_STATE_RELEASED); zwlr_virtual_pointer_v1_frame(p); wl_display_flush(d); usleep(100000);
 zwlr_virtual_pointer_v1_destroy(p); zwlr_virtual_pointer_manager_v1_destroy(manager); wl_display_disconnect(d); return 0;
}''')
    subprocess.run(['cc','-D_DEFAULT_SOURCE','-o',str(root/'pointer'),str(root/'pointer.c'),str(root/'virtual.c'),'-lwayland-client'],check=True)
    env={**os.environ,'HOME':d,'XDG_CONFIG_HOME':str(root/'config'),'XDG_RUNTIME_DIR':str(runtime),'DBUS_SESSION_BUS_ADDRESS':'unix:path='+d+'/none','DBUS_SYSTEM_BUS_ADDRESS':'unix:path='+d+'/none','LD_LIBRARY_PATH':str(args.labwc_root / 'usr/lib'),'WLR_BACKENDS':'headless','WLR_HEADLESS_OUTPUTS':'1','WLR_RENDERER':'gles2','WLR_RENDER_DRM_DEVICE':args.render_node}
    compositor=subprocess.Popen([str(args.labwc_root / 'usr/bin/labwc')],env=env,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        for _ in range(100):
            sockets=[p for p in runtime.glob('wayland-*') if p.is_socket()]
            if sockets: break
            time.sleep(.05)
        else: raise RuntimeError('No isolated socket')
        env['WAYLAND_DISPLAY']=sockets[0].name
        for name,points,expected in [('window',(200,150,200,150),'300x200+100+100'),('display',(900,500,900,500),'1280x720+0+0'),('drag',(500,300,700,450),'201x151+500+300')]:
            selector=subprocess.Popen(['slurp','-o','-f','%wx%h+%x+%y'],env=env,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
            selector.stdin.write(b'100,100 300x200\n'); selector.stdin.close(); selector.stdin=None
            time.sleep(.5)
            subprocess.run([str(root/'pointer'),*(str(v) for v in points)],env=env,check=True,timeout=5)
            out,err=selector.communicate(timeout=5)
            actual=out.decode().strip(); assert selector.returncode==0 and actual==expected,(name,actual,err)
            print(name,actual)
        selector=subprocess.Popen(['slurp','-o','-f','%wx%h+%x+%y'],env=env,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
        selector.stdin.close(); selector.stdin=None; time.sleep(.5)
        for _ in range(10):
            subprocess.run(['wtype','-k','Escape'],env=env,check=True)
            time.sleep(.2)
            if selector.poll() is not None: break
        try:
            out,err=selector.communicate(timeout=2)
            assert selector.returncode!=0 and not out
        finally:
            if selector.poll() is None:
                selector.kill()
                selector.wait(timeout=5)
        print('cancel passed')
    finally:
        compositor.terminate(); compositor.wait(timeout=5)
