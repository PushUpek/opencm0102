/* Move the verified game window on-screen and give it focus.
 *
 * The CM01/02 window can end up far outside the visible desktop (observed at
 * x = -2795), where Wine's ClientToScreen still reports large negative screen
 * coordinates and SetCursorPos no longer lands on the game. This helper checks
 * the window identity, moves it to a safe origin and raises it.
 *
 * Usage: win_focus.exe <pid> <hwnd> [x y]
 */
#include <windows.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(int argc, char **argv) {
    if (argc < 3) return 1;
    DWORD expected = (DWORD)strtoul(argv[1], NULL, 0);
    HWND window = (HWND)(uintptr_t)strtoul(argv[2], NULL, 0);
    int x = argc >= 5 ? atoi(argv[3]) : 40;
    int y = argc >= 5 ? atoi(argv[4]) : 40;
    DWORD actual = 0;
    char title[128] = {0};
    GetWindowThreadProcessId(window, &actual);
    GetWindowTextA(window, title, sizeof(title));
    if (actual != expected || !IsWindowVisible(window) ||
        strcmp(title, "Championship Manager 01/02")) {
        fprintf(stderr, "game window identity mismatch\n");
        return 2;
    }
    if (!SetWindowPos(window, HWND_TOP, x, y, 0, 0,
                      SWP_NOSIZE | SWP_SHOWWINDOW)) return 3;
    if (!SetForegroundWindow(window) && GetForegroundWindow() != window) return 4;
    RECT r;
    if (!GetWindowRect(window, &r)) return 5;
    printf("window %ld,%ld\n", (long)r.left, (long)r.top);
    return 0;
}
