/* Apply MyArch colors and identify file dialogs in the GTK portal process. */
#include <gdk/gdkwayland.h>
#include <gmodule.h>
#include <gtk/gtk.h>

static const char chooser_id[] = "myarch-file-chooser";
static GdkScreen *chooser_screen;
static GFile *palette_file;
static GFileMonitor *palette_monitor;
static GtkCssProvider *current_palette;

static void reload_palette(void)
{
    g_autofree char *css = NULL;
    g_autoptr(GError) error = NULL;
    g_autoptr(GtkCssProvider) next = NULL;
    GtkSettings *settings = gtk_settings_get_for_screen(chooser_screen);

    if (g_file_load_contents(palette_file, NULL, &css, NULL, NULL, &error)) {
        next = gtk_css_provider_new();
        if (!gtk_css_provider_load_from_data(next, css, -1, &error)) {
            g_warning("MyArch file chooser palette: %s", error->message);
            return;
        }
        g_object_set(settings, "gtk-application-prefer-dark-theme",
                     g_str_has_prefix(css, "/* MyArch file chooser: dark */"), NULL);
    } else if (g_error_matches(error, G_IO_ERROR, G_IO_ERROR_NOT_FOUND)) {
        gtk_settings_reset_property(settings, "gtk-application-prefer-dark-theme");
    } else {
        g_warning("MyArch file chooser palette: %s", error->message);
        return;
    }

    if (current_palette) {
        gtk_style_context_remove_provider_for_screen(chooser_screen, GTK_STYLE_PROVIDER(current_palette));
        g_clear_object(&current_palette);
    }
    if (next) {
        gtk_style_context_add_provider_for_screen(chooser_screen, GTK_STYLE_PROVIDER(next),
                                                  GTK_STYLE_PROVIDER_PRIORITY_APPLICATION);
        current_palette = g_steal_pointer(&next);
    }
}

static void palette_changed(GFileMonitor *monitor, GFile *file, GFile *other,
                            GFileMonitorEvent event, gpointer data)
{
    if (g_file_equal(file, palette_file) || (other && g_file_equal(other, palette_file)))
        reload_palette();
}

static void monitor_palette(GdkScreen *screen)
{
    chooser_screen = screen;
    g_autofree char *directory = g_build_filename(g_get_user_cache_dir(), "myarchlinux", "file-chooser", NULL);
    g_autoptr(GFile) parent = g_file_new_for_path(directory);
    palette_file = g_file_get_child(parent, "colors.css");
    if (g_mkdir_with_parents(directory, 0700) == 0) {
        palette_monitor = g_file_monitor_directory(parent, G_FILE_MONITOR_WATCH_MOVES, NULL, NULL);
        if (palette_monitor)
            g_signal_connect(palette_monitor, "changed", G_CALLBACK(palette_changed), NULL);
    }
    reload_palette();
}

static void identify_toplevel(GtkWidget *widget, gpointer data)
{
    GdkWindow *window = gtk_widget_get_window(widget);
    if (GDK_IS_WAYLAND_WINDOW(window))
        gdk_wayland_window_set_application_id(window, chooser_id);
}

static gboolean prepare_chooser(GSignalInvocationHint *hint, guint count,
                                const GValue *values, gpointer data)
{
    GtkWidget *widget = g_value_get_object(&values[0]);
    if (!GTK_IS_FILE_CHOOSER_DIALOG(widget))
        return TRUE;

    gtk_style_context_add_class(gtk_widget_get_style_context(widget), chooser_id);
    if (!chooser_screen)
        monitor_palette(gtk_widget_get_screen(widget));

    /* GTK creates the Wayland toplevel during map, before its first draw. */
    g_signal_connect_after(widget, "map", G_CALLBACK(identify_toplevel), NULL);
    return TRUE;
}

G_MODULE_EXPORT void gtk_module_init(gint *argc, gchar ***argv)
{
    gpointer widget_class = g_type_class_ref(GTK_TYPE_WIDGET);
    g_signal_add_emission_hook(g_signal_lookup("realize", GTK_TYPE_WIDGET), 0,
                               prepare_chooser, NULL, NULL);
    g_type_class_unref(widget_class);
}
