#include <emscripten/emscripten.h>
#include <emscripten/html5.h>

extern void web_init(void);
extern void web_frame(void);
extern void web_shutdown(void);
extern void web_on_resize(int w, int h);

static EM_BOOL on_window_resize(int event_type, const EmscriptenUiEvent *ui_event, void *user_data) {
    (void)event_type;
    (void)ui_event;
    (void)user_data;
    double css_w = 0, css_h = 0;
    emscripten_get_element_css_size("#canvas", &css_w, &css_h);
    if (css_w >= 320 && css_h >= 240) {
        web_on_resize((int)css_w, (int)css_h);
    }
    return EM_FALSE;
}

int main(void) {
    web_init();

    double css_w = 0, css_h = 0;
    emscripten_get_element_css_size("#canvas", &css_w, &css_h);
    if (css_w >= 320 && css_h >= 240) {
        web_on_resize((int)css_w, (int)css_h);
    }
    emscripten_set_resize_callback(EMSCRIPTEN_EVENT_TARGET_WINDOW, NULL, EM_FALSE, on_window_resize);

    emscripten_set_main_loop(web_frame, 0, 1);
    web_shutdown();
    return 0;
}
