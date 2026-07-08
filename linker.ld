MEMORY {
    BOOT2 (rx) : ORIGIN = 0x10000000, LENGTH = 256
    FLASH (rx) : ORIGIN = 0x10000100, LENGTH = 16K
    RAM   (rwx): ORIGIN = 0x20000000, LENGTH = 264K
}

SECTIONS {
    .boot2 : {
        *(.boot2)
    } > BOOT2

    .vectors : {
        KEEP(*(.vectors))
    } > FLASH

    .text : {
        *(.text*)
    } > FLASH
}

ENTRY(Reset_Handler)