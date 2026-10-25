#include <windows.h>
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>

static int rd(HANDLE p, uintptr_t a, void *buf, SIZE_T n) {
    SIZE_T got = 0;
    return ReadProcessMemory(p, (LPCVOID)a, buf, n, &got) && got == n;
}

int main(int argc, char **argv) {
    if (argc < 2) { fprintf(stderr, "usage: game_find_match <pid>\n"); return 1; }
    DWORD pid = strtoul(argv[1], NULL, 0);
    HANDLE p = OpenProcess(PROCESS_VM_READ | PROCESS_QUERY_INFORMATION, FALSE, pid);
    if (!p) { fprintf(stderr, "OpenProcess %lu\n", GetLastError()); return 2; }
    SYSTEM_INFO si; GetSystemInfo(&si);
    uintptr_t addr = (uintptr_t)si.lpMinimumApplicationAddress;
    uintptr_t max = (uintptr_t)si.lpMaximumApplicationAddress;
    unsigned char *buf = malloc(1 << 20);
    int found = 0;
    while (addr < max) {
        MEMORY_BASIC_INFORMATION mbi;
        if (!VirtualQueryEx(p, (LPCVOID)addr, &mbi, sizeof(mbi))) break;
        uintptr_t base = (uintptr_t)mbi.BaseAddress;
        size_t size = mbi.RegionSize;
        if (mbi.State == MEM_COMMIT && (mbi.Protect & (PAGE_READWRITE | PAGE_WRITECOPY | PAGE_EXECUTE_READWRITE)) && size >= 8) {
            size_t off = 0;
            while (off + 8 < size) {
                size_t chunk = size - off; if (chunk > (1 << 20)) chunk = 1 << 20;
                if (!rd(p, base + off, buf, chunk)) break;
                for (size_t i = 0; i + 8 < chunk; i += 2) {
                    int16_t clock = *(int16_t *)(buf + i);
                    int16_t period = *(int16_t *)(buf + i + 4);
                    if (clock < 0 || clock > 5 || period < 0 || period > 0x400) continue;
                    uintptr_t caddr = base + off + i;
                    uintptr_t obj = caddr - 0x8ed0;
                    if (obj < 0x01000000) continue;
                    unsigned char st = 0, side = 0, bx = 0, by = 0, sh = 0, sa = 0;
                    if (!rd(p, obj + 0x8eb2, &st, 1)) continue;
                    if (!rd(p, obj + 0x8eae, &side, 1)) continue;
                    if (!rd(p, obj + 0x8ea7, &bx, 1)) continue;
                    if (!rd(p, obj + 0x8ea8, &by, 1)) continue;
                    if (!rd(p, obj + 0xf5bd, &sh, 1)) continue;
                    if (!rd(p, obj + 0xf5f3, &sa, 1)) continue;
                    if (st > 8 || side > 1 || bx > 8 || by > 11 || sh > 20 || sa > 20) continue;
                    uint32_t club = 0, players = 0, sel = 0;
                    if (!rd(p, obj + 0x4792, &club, 4) || club < 0x10000 || club > 0x7fff0000) continue;
                    if (!rd(p, obj + 0x19, &players, 4) || players < 0x10000 || players > 0x7fff0000) continue;
                    if (!rd(p, obj + 0xf57a, &sel, 4)) continue;
                    if (sel != 0 && (sel < 0x10000 || sel > 0x7fff0000)) continue;
                    unsigned char probe_byte = 0;
                    if (!rd(p, club, &probe_byte, 1)) continue;
                    if (!rd(p, players, &probe_byte, 1)) continue;
                    if (sel != 0 && !rd(p, sel, &probe_byte, 1)) continue;
                    printf("obj=0x%08lx clock=%d period=%d state=%u side=%u ball=%u,%u score=%u-%u club=0x%08x players=0x%08x sel=0x%08x\n",
                           (unsigned long)obj, clock, period, st, side, bx, by, sh, sa, club, players, sel);
                    if (++found >= 400) { free(buf); CloseHandle(p); return 0; }
                }
                off += chunk;
            }
        }
        addr = base + size;
        if (addr <= base) break;
    }
    printf("found=%d\n", found);
    free(buf); CloseHandle(p); return 0;
}
