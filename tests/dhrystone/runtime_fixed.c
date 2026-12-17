#include <stddef.h>
static unsigned char heap[128] __attribute__((aligned(4))); static unsigned used;
void *malloc(unsigned n) { unsigned p=(used+3u)&~3u; if(p+n>sizeof(heap)) return 0; used=p+n; return heap+p; }
#ifdef DHRY_WORD_STRINGS
#include <stdint.h>
typedef unsigned int string_word __attribute__((may_alias));
typedef char string_word_must_be_32_bits[sizeof(string_word) == 4 ? 1 : -1];
#define HAS_ZERO_BYTE(v) (((v) - 0x01010101u) & ~(v) & 0x80808080u)

/* Aligned word reads stay within a naturally aligned memory word. Copy only
   zero-free words, so the destination is never written past the terminator. */
char *strcpy(char *d, const char *s)
{
    char *result = d;
    if ((((uintptr_t)d ^ (uintptr_t)s) & 3u) == 0) {
        while (((uintptr_t)s & 3u) != 0) {
            if (!(*d++ = *s++)) return result;
        }
        for (;;) {
            string_word value = *(const string_word *)s;
            if (HAS_ZERO_BYTE(value)) break;
            *(string_word *)d = value;
            d += 4;
            s += 4;
        }
    }
    while ((*d++ = *s++) != 0) {}
    return result;
}

int strcmp(const char *a, const char *b)
{
    if ((((uintptr_t)a ^ (uintptr_t)b) & 3u) == 0) {
        while (((uintptr_t)a & 3u) != 0) {
            unsigned char x = (unsigned char)*a++, y = (unsigned char)*b++;
            if (x != y || x == 0) return (int)x - (int)y;
        }
        for (;;) {
            string_word x = *(const string_word *)a;
            string_word y = *(const string_word *)b;
            if (x != y || HAS_ZERO_BYTE(x)) break;
            a += 4;
            b += 4;
        }
    }
    while (*a && *a == *b) { a++; b++; }
    return (unsigned char)*a - (unsigned char)*b;
}
#else
char *strcpy(char *d,const char *s) { char *r=d; while((*d++=*s++)!=0){} return r; }
int strcmp(const char *a,const char *b) { while(*a && *a==*b){a++;b++;} return (unsigned char)*a-(unsigned char)*b; }
#endif
void *memcpy(void *d, const void *s, unsigned n) { unsigned char *o=d; const unsigned char *i=s; while(n--) *o++=*i++; return d; }

long time(long *t) { (void)t; return 0; }
