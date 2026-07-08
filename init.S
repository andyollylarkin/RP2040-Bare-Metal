.syntax unified
.cpu cortex-m0plus
.thumb

.section .vectors, "a"
.word (0x20000000 + 264*1024)   /* initial SP */
.word (Reset_Handler + 1)
.rept 14
.word (Default_Handler + 1)
.endr

.section .text
.thumb_func
.global Reset_Handler
Reset_Handler:
    ldr   r0, =RESETS_RESET_CLR
    ldr   r1, =RESETS_MASK
    str   r1, [r0]

    ldr   r0, =RESETS_RESET_DONE
wait_reset:
    ldr   r1, [r0]
    ldr   r2, =RESETS_MASK
    ands  r1, r2
    cmp   r1, r2
    bne   wait_reset

    ldr   r0, =PADS_GPIO25
    movs  r1, #0
    str   r1, [r0]

    ldr   r0, =IO_GPIO25_CTRL
    movs  r1, #5
    str   r1, [r0]

    ldr   r0, =SIO_GPIO_OE_SET
    ldr   r1, =GPIO25_MASK
    str   r1, [r0]

    ldr   r0, =SIO_GPIO_OUT_SET
    ldr   r1, =GPIO25_MASK
    str   r1, [r0]

hang:
    b     hang

.thumb_func
Default_Handler:
    b .

.equ RESETS_RESET_CLR,  0x4000f000
.equ RESETS_RESET_DONE, 0x4000c008
.equ RESETS_MASK,       0x120     
.equ PADS_GPIO25,       0x4001c068
.equ IO_GPIO25_CTRL,    0x400140cc
.equ SIO_GPIO_OE_SET,   0xd0000024
.equ SIO_GPIO_OUT_SET,  0xd0000014
.equ GPIO25_MASK,       0x02000000