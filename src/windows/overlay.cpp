#include <windows.h>
#include <dwmapi.h>
#pragma comment(lib, "Dwmapi.lib")

namespace veilguard {
    static HWND overlay = nullptr;

    void show_overlay() {
        if (overlay) return;
        HINSTANCE hInst = GetModuleHandle(NULL);
        overlay = CreateWindowEx(
            WS_EX_LAYERED | WS_EX_TOPMOST | WS_EX_TRANSPARENT,
            L"STATIC", L"",
            WS_POPUP, 0, 0,
            GetSystemMetrics(SM_CXSCREEN), GetSystemMetrics(SM_CYSCREEN),
            NULL, NULL, hInst, NULL);
        SetLayeredWindowAttributes(overlay, 0, 200, LWA_ALPHA);
        ShowWindow(overlay, SW_SHOW);
    }
    void hide_overlay() {
        if (!overlay) return;
        DestroyWindow(overlay);
        overlay = nullptr;
    }
}
