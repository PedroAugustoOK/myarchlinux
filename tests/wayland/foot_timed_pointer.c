#include <wayland-client.h>
#include <linux/input-event-codes.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include "virtual.h"
static struct zwlr_virtual_pointer_manager_v1 *manager;
static void global(void *data, struct wl_registry *r, uint32_t id, const char *name, uint32_t v) {
    (void)data; (void)v;
    if (strcmp(name, zwlr_virtual_pointer_manager_v1_interface.name) == 0)
        manager = wl_registry_bind(r, id, &zwlr_virtual_pointer_manager_v1_interface, 1);
}
static void remove_global(void *data, struct wl_registry *r, uint32_t id) {(void)data; (void)r; (void)id;}
static const struct wl_registry_listener listener={.global=global,.global_remove=remove_global};
int main(int argc, char **argv) {
    struct wl_display *d=wl_display_connect(NULL); if(!d) return 2;
    struct wl_registry *r=wl_display_get_registry(d); wl_registry_add_listener(r,&listener,NULL);wl_display_roundtrip(d);
    if(!manager) return 3;
    struct zwlr_virtual_pointer_v1 *p=zwlr_virtual_pointer_manager_v1_create_virtual_pointer(manager,NULL);
    zwlr_virtual_pointer_v1_motion_absolute(p,1,432,280,1280,720); zwlr_virtual_pointer_v1_frame(p);wl_display_flush(d);usleep(100000);
    if(argc>1 && strcmp(argv[1],"scroll")==0) {
        zwlr_virtual_pointer_v1_axis_discrete(p,2,WL_POINTER_AXIS_VERTICAL_SCROLL,wl_fixed_from_int(-15),-1);
        zwlr_virtual_pointer_v1_frame(p);wl_display_flush(d);usleep(250000);
    } else {
        zwlr_virtual_pointer_v1_button(p,2,BTN_LEFT,WL_POINTER_BUTTON_STATE_PRESSED);zwlr_virtual_pointer_v1_frame(p);wl_display_flush(d);usleep(100000);
        zwlr_virtual_pointer_v1_motion_absolute(p,3,485,280,1280,720);zwlr_virtual_pointer_v1_frame(p);wl_display_flush(d);usleep(100000);
        zwlr_virtual_pointer_v1_button(p,4,BTN_LEFT,WL_POINTER_BUTTON_STATE_RELEASED);zwlr_virtual_pointer_v1_frame(p);wl_display_flush(d);usleep(100000);
    }
    zwlr_virtual_pointer_v1_destroy(p);zwlr_virtual_pointer_manager_v1_destroy(manager);wl_display_disconnect(d);return 0;
}
