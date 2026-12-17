#define DHRY_WORD_STRINGS
#define strcpy test_strcpy
#define strcmp test_strcmp
#define memcpy test_memcpy
#define malloc test_malloc
#define time test_time
#include "runtime_fixed.c"

static int sign(int value) { return (value > 0) - (value < 0); }
static int reference_compare(const unsigned char *a, const unsigned char *b)
{
    while (*a && *a == *b) { ++a; ++b; }
    return (int)*a - (int)*b;
}

int main(void)
{
    unsigned int a_words[24], b_words[24], out_words[24];
    unsigned char *a = (unsigned char *)a_words;
    unsigned char *b = (unsigned char *)b_words;
    unsigned char *out = (unsigned char *)out_words;
    int i, n, x, y;
    for (n = 0; n <= 64; ++n) {
        for (x = 0; x < 4; ++x) for (y = 0; y < 4; ++y) {
            for (i = 0; i < 96; ++i) a[i] = b[i] = out[i] = 0xa5;
            for (i = 0; i < n; ++i) a[x + i] = b[y + i] = (unsigned char)(1 + i * 3);
            a[x + n] = b[y + n] = 0;
            if (test_strcpy((char *)(out + y), (char *)(a + x)) != (char *)(out + y)) return 1;
            for (i = 0; i < 96; ++i) {
                unsigned char expected = i >= y && i <= y + n ? a[x + i - y] : 0xa5;
                if (out[i] != expected) return 2;
            }
            if (test_strcmp((char *)(a + x), (char *)(b + y)) != 0) return 3;
            for (i = 0; i <= n; ++i) {
                unsigned char saved = b[y + i];
                b[y + i] = (unsigned char)(saved ^ 0x80);
                if (sign(test_strcmp((char *)(a + x), (char *)(b + y))) !=
                    sign(reference_compare(a + x, b + y))) return 4;
                b[y + i] = saved;
            }
        }
    }
    return 0;
}
