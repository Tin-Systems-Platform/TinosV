.section .limine_requests, "a"
.balign 8
.global limine_requests_start_marker
limine_requests_start_marker:
    .quad 0xf6b8f4b39de7d1ae
    .quad 0xfab91a6940fcb9cf
    .quad 0x785c6ed015d3e316
    .quad 0x181e920a7852b9d9

.global limine_base_revision
limine_base_revision:
    .quad 0xf9562b2d5c95a6c8
    .quad 0x6a7b384944536bdc
    .quad 0

.balign 8
.global limine_framebuffer_request
limine_framebuffer_request:
    .quad 0xc7b1dd30df4c8b88
    .quad 0x0a82e883a194f07b
    .quad 0x9d5827dcd881dd75
    .quad 0xa3148604f6fab11b
    .quad 0
    .quad 0

.global limine_requests_end_marker
limine_requests_end_marker:
    .quad 0xadc0e0531bb10d03
    .quad 0x9572709f31764c62

.text
.global limine_entry
.type limine_entry,@function
limine_entry:
    cli
    cld
    mov %cr0, %rax
    and $~(1 << 2), %rax
    or $(1 << 1), %rax
    mov %rax, %cr0
    mov %cr4, %rax
    or $((1 << 9) | (1 << 10)), %rax
    mov %rax, %cr4
    fninit
    xor %edi, %edi
    xor %esi, %esi
    and $-16, %rsp
    call main
1:
    hlt
    jmp 1b
.size limine_entry, .-limine_entry

.global limine_get_framebuffer
.type limine_get_framebuffer,@function
limine_get_framebuffer:
    xor %eax, %eax
    mov limine_framebuffer_request+40(%rip), %rax
    test %rax, %rax
    jz 1f
    mov 16(%rax), %rax
    test %rax, %rax
    jz 1f
    mov (%rax), %rax
    test %rax, %rax
    jz 1f
    mov 0(%rax), %rcx
    mov %rcx, 0(%rdi)
    mov 8(%rax), %rcx
    mov %rcx, 8(%rdi)
    mov 16(%rax), %rcx
    mov %rcx, 16(%rdi)
    mov 24(%rax), %rcx
    mov %rcx, 24(%rdi)
    movzwq 32(%rax), %rcx
    mov %rcx, 32(%rdi)
    ret
1:
    movq $0, 0(%rdi)
    ret
.size limine_get_framebuffer, .-limine_get_framebuffer

.section .note.GNU-stack,"",@progbits
