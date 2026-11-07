#define main unused_penalty_main
#include "main.c"
#undef main

/* Set up only the native fragment's row register and two stack operands. */
static __attribute__((naked)) void update(unsigned char *row, int scored, int conceded, void *code) {
    __asm__ volatile(
        "pushl %esi\n"
        "subl $0x60, %esp\n"
        "movl 0x68(%esp), %esi\n"
        "movl 0x6c(%esp), %eax\n"
        "movb %al, 0x4d(%esp)\n"
        "movl 0x70(%esp), %eax\n"
        "movb %al, 0x4e(%esp)\n"
        "call *0x74(%esp)\n"
        "fstp %st(0)\n"
        "addl $0x60, %esp\n"
        "popl %esi\n"
        "ret\n");
}

static uint32_t seed = 0x1976cafe;
static uint32_t next_word(void) {
    seed = seed * 1664525u + 1013904223u;
    return seed >> 8;
}

int main(int argc, char **argv) {
    if (argc != 3) die("arguments");
    unsigned char *image = map_image(argv[1]);
    unsigned char *code = image + 0x496436;
    const unsigned char first[] = {0x66, 0xff, 0x46, 0x02};
    const unsigned char last[] = {0xdd, 0x5e, 0x20, 0x8b};
    if (memcmp(code, first, sizeof(first)) ||
        memcmp(image + 0x49653c, last, sizeof(last))) die("club history fragment bytes");
    image[0x49653f] = 0xc3;
    FlushInstructionCache(GetCurrentProcess(), code, 0x10a);

    FILE *out = fopen(argv[2], "wb");
    if (!out) die("output");
    const uint16_t controls[] = {0x7f, 0x27f, 0x37f};
    for (int mode = 0; mode < 3; mode++) {
        for (int sample = 0; sample < 2048; sample++) {
            unsigned char row[40];
            for (int i = 0; i < 40; i++) row[i] = (unsigned char)next_word();
            if (sample < 1024) {
                for (int at = 2; at < 16; at += 2) {
                    uint16_t value = sample == 0 ? 0 : (uint16_t)(next_word() % 400);
                    memcpy(row + at, &value, 2);
                }
            }
            int8_t scored = (int8_t)(next_word() % 12);
            int8_t conceded = sample % 3 == 0 ? scored : (int8_t)(next_word() % 12);
            if (sample >= 1536) {
                scored = (int8_t)next_word();
                conceded = (int8_t)next_word();
            }
            unsigned char metadata[] = {(unsigned char)mode, (unsigned char)scored, (unsigned char)conceded};
            if (fwrite(metadata, 1, sizeof(metadata), out) != sizeof(metadata) ||
                fwrite(row, 1, sizeof(row), out) != sizeof(row)) die("write input");
            __asm__ volatile("fnclex; fldcw %0"::"m"(controls[mode]));
            update(row, scored, conceded, code);
            if (fwrite(row, 1, sizeof(row), out) != sizeof(row)) die("write result");
        }
    }
    if (fclose(out)) die("close");
    return 0;
}
