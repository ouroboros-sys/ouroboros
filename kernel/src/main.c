#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdnoreturn.h>
#include <arch/instr.h>

void kmain(uint32_t magic, uintptr_t addr) {
    hcf();
}
