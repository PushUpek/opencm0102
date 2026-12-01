#include <emscripten/emscripten.h>

extern void web_init(void);
extern void web_frame(void);
extern void web_shutdown(void);

int main(void) {
    // raylib's PLATFORM_WEB backend (with FLAG_WINDOW_RESIZABLE) automatically
    // sizes the canvas to window.innerWidth x window.innerHeight and updates
    // SetupViewport() on every browser resize without stretching.
    web_init();
    emscripten_set_main_loop(web_frame, 0, 1);
    web_shutdown();
    return 0;
}
