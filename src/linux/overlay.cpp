#include <X11/Xlib.h>

namespace veilguard {
    static Display* dpy = nullptr;
    static Window win;

    void show_overlay() {
        if (dpy) return;
        dpy = XOpenDisplay(nullptr);
        int scr = DefaultScreen(dpy);
        win = XCreateSimpleWindow(
            dpy, RootWindow(dpy, scr),
            0, 0, DisplayWidth(dpy, scr), DisplayHeight(dpy, scr),
            0, BlackPixel(dpy, scr), BlackPixel(dpy, scr));
        XSetWindowAttributes attr;
        attr.override_redirect = True;
        XChangeWindowAttributes(dpy, win, CWOverrideRedirect, &attr);
        XMapRaised(dpy, win);
        XFlush(dpy);
    }

    void hide_overlay() {
        if (!dpy) return;
        XDestroyWindow(dpy, win);
        XCloseDisplay(dpy);
        dpy = nullptr;
    }
}
