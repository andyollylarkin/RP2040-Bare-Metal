CC       := arm-none-eabi-gcc
LD       := arm-none-eabi-ld
OBJCOPY  := arm-none-eabi-objcopy
PADCHECK := python3 ./pad_checksum.py

CFLAGS   := -mcpu=cortex-m0plus -mthumb -Wall -Wextra
LDFLAGS  := -T linker.ld

TARGET   := firmware

.PHONY: all clean

all: $(TARGET).uf2

boot2.o: ./boot2/boot2_w25q080.S
	$(CC) $(CFLAGS) -c $< -o $@

boot2_linked.elf: boot2.o
	$(LD) -Ttext=0x10000000 $< -o $@

boot2_only.bin: boot2_linked.elf
	$(OBJCOPY) -O binary --only-section=.text $< $@

boot2_padded.S: boot2_only.bin pad_checksum.py
	$(PADCHECK) -s 0xffffffff $< $@

boot2_padded.o: boot2_padded.S
	$(CC) $(CFLAGS) -c $< -o $@

init.o: init.S
	$(CC) $(CFLAGS) -c $< -o $@

$(TARGET).elf: boot2_padded.o init.o linker.ld
	$(LD) $(LDFLAGS) boot2_padded.o init.o -o $@

$(TARGET).uf2: $(TARGET).elf
	elf2uf2-rs ./$(TARGET).elf $@

clean:
	rm -f *.o *.elf *.bin *.uf2 boot2_padded.S