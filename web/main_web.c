#include <emscripten/emscripten.h>
#include <emscripten/html5.h>

extern void web_init(void);
extern void web_frame(void);
extern void web_shutdown(void);

// raylib C symbols statically linked from libraylib.web.a
extern int GetScreenWidth(void);
extern int GetScreenHeight(void);
extern void SetWindowSize(int width, int height);
extern void SetMouseScale(float scaleX, float scaleY);

static float g_last_dpr = 0.0f;

static void sync_web_hidpi(void) {
    double dpr = emscripten_get_device_pixel_ratio();
    if (dpr < 1.0) dpr = 1.0;
    if (dpr > 3.0) dpr = 3.0;
    int css_w = EM_ASM_INT({ return Math.max(320, Math.round(window.innerWidth)); });
    int css_h = EM_ASM_INT({ return Math.max(240, Math.round(window.innerHeight)); });
    int fb_w = (int)(css_w * dpr + 0.5);
    int fb_h = (int)(css_h * dpr + 0.5);
    if (GetScreenWidth() != fb_w || GetScreenHeight() != fb_h || (float)dpr != g_last_dpr) {
        g_last_dpr = (float)dpr;
        SetWindowSize(fb_w, fb_h);
        SetMouseScale((float)(1.0 / dpr), (float)(1.0 / dpr));
    }
}

static void web_frame_hidpi(void) {
    sync_web_hidpi();
    web_frame();
}

int main(void) {
    web_init();
    sync_web_hidpi();
    emscripten_set_main_loop(web_frame_hidpi, 0, 1);
    web_shutdown();
    return 0;
}
