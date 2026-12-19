#pragma once

#include <limine.h>

__attribute__((used, section(".limine_requests")))
extern uint64_t limine_base_revision[];


__attribute__((used, section(".limine_requests")))
struct limine_framebuffer_request framebuffer_request = {
    .id = LIMINE_FRAMEBUFFER_REQUEST_ID,
    .revision = 0
};