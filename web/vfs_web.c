#include <dirent.h>
#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <sys/stat.h>
#include <unistd.h>

void *em_malloc(size_t size) { return malloc(size); }
void *em_calloc(size_t num, size_t size) { return calloc(num, size); }
void *em_realloc(void *ptr, size_t size) { return realloc(ptr, size); }
void em_free(void *ptr) { free(ptr); }

int vfs_web_exists(const char *path) {
    if (!path || !path[0]) return 0;
    struct stat st;
    return stat(path, &st) == 0 ? 1 : 0;
}

int vfs_web_is_dir(const char *path) {
    if (!path || !path[0]) return 0;
    struct stat st;
    if (stat(path, &st) != 0) return 0;
    return S_ISDIR(st.st_mode) ? 1 : 0;
}

int64_t vfs_web_file_size(const char *path) {
    if (!path || !path[0]) return -1;
    struct stat st;
    if (stat(path, &st) != 0) return -1;
    if (S_ISDIR(st.st_mode)) return -1;
    return (int64_t)st.st_size;
}

int64_t vfs_web_read_file(const char *path, void *dst, int64_t max_len) {
    if (!path || !path[0] || !dst || max_len < 0) return -1;
    FILE *f = fopen(path, "rb");
    if (!f) return -1;
    size_t n = fread(dst, 1, (size_t)max_len, f);
    fclose(f);
    return (int64_t)n;
}

int vfs_web_mkdir_all(const char *path) {
    if (!path || !path[0]) return 0;
    char tmp[1024];
    size_t len = strlen(path);
    if (len >= sizeof(tmp)) return 0;
    memcpy(tmp, path, len + 1);
    if (len > 1 && tmp[len - 1] == '/') tmp[len - 1] = '\0';

    for (char *p = tmp + 1; *p; p++) {
        if (*p == '/') {
            *p = '\0';
            if (mkdir(tmp, 0755) != 0 && errno != EEXIST) {
                return 0;
            }
            *p = '/';
        }
    }
    if (mkdir(tmp, 0755) != 0 && errno != EEXIST) {
        return 0;
    }
    return 1;
}

int vfs_web_write_file(const char *path, const void *src, int64_t len) {
    if (!path || !path[0] || len < 0) return 0;
    // Ensure parent directory exists
    const char *slash = strrchr(path, '/');
    if (slash && slash > path) {
        char dir[1024];
        size_t dlen = (size_t)(slash - path);
        if (dlen < sizeof(dir)) {
            memcpy(dir, path, dlen);
            dir[dlen] = '\0';
            vfs_web_mkdir_all(dir);
        }
    }
    FILE *f = fopen(path, "wb");
    if (!f) return 0;
    size_t written = 0;
    if (len > 0 && src) {
        written = fwrite(src, 1, (size_t)len, f);
    }
    fclose(f);
    return written == (size_t)len ? 1 : 0;
}

int vfs_web_remove(const char *path) {
    if (!path || !path[0]) return 0;
    return remove(path) == 0 ? 1 : 0;
}

static int has_ext_ci(const char *name, const char *ext) {
    if (!ext || !ext[0]) return 1;
    size_t nlen = strlen(name);
    size_t elen = strlen(ext);
    if (nlen < elen) return 0;
    return strcasecmp(name + (nlen - elen), ext) == 0;
}

int vfs_web_list_ext(const char *dir, const char *ext, unsigned char *buf, int buf_cap) {
    if (!dir || !dir[0] || !buf || buf_cap <= 0) return 0;
    DIR *d = opendir(dir);
    if (!d) return 0;
    int pos = 0;
    struct dirent *ent;
    while ((ent = readdir(d)) != NULL) {
        const char *name = ent->d_name;
        if (strcmp(name, ".") == 0 || strcmp(name, "..") == 0) continue;
        if (!has_ext_ci(name, ext)) continue;
        int nlen = (int)strlen(name);
        if (pos + nlen + 1 > buf_cap) break;
        memcpy(buf + pos, name, (size_t)nlen);
        pos += nlen;
        buf[pos++] = '\0';
    }
    closedir(d);
    return pos;
}
