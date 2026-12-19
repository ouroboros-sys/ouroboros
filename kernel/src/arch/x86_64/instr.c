#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

void hcf(void) {
    for (;;) {
        asm volatile ("hlt" ::: "memory");
    }
}