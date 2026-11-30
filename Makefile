# Make sure that you have V installed and that it is in your PATH. You can get it from https://vlang.io
V ?= v
CC ?= clang
# Make sure that you have Limine installed and that the path below points to the directory where limine-bios.sys and limine-bios-cd.bin are located. 
# You can get Limine from https://github.com/limine-bootloader/limine
LIMINE_DATA ?= /usr/local/share/limine
BUILD := build

.PHONY: all clean run
all: $(BUILD)/TinosV.iso

$(BUILD)/limine_requests.o: boot/limine_requests.S
	mkdir -p $(BUILD)
	$(CC) -c -o $@ $<

$(BUILD)/kernel.elf: $(shell find src -name '*.v') builtin/output.v $(BUILD)/limine_requests.o linker.ld
	$(V) -enable-globals -path 'src|@vlib' -bare-builtin-dir '$(CURDIR)/builtin' -os linux -freestanding -cc $(CC) -cflags '-mno-red-zone -mcmodel=kernel -fno-pie -fno-stack-protector' -cflags '$(CURDIR)/$(BUILD)/limine_requests.o' -cflags '-Wl,-T,$(CURDIR)/linker.ld' -cflags '-Wl,--build-id=none' -o $@ src

$(BUILD)/TinosV.iso: $(BUILD)/kernel.elf limine.conf
	mkdir -p $(BUILD)/iso/boot
	cp $(BUILD)/kernel.elf $(BUILD)/iso/boot/kernel.elf
	cp limine.conf $(BUILD)/iso/limine.conf
	cp $(LIMINE_DATA)/limine-bios.sys $(BUILD)/iso/boot/
	cp $(LIMINE_DATA)/limine-bios-cd.bin $(BUILD)/iso/boot/
	xorriso -as mkisofs -b boot/limine-bios-cd.bin -no-emul-boot -boot-load-size 4 \
		-boot-info-table -R -J -o $@ $(BUILD)/iso

run: $(BUILD)/TinosV.iso
	qemu-system-x86_64 -M q35 -m 256M -cdrom $< -serial stdio

clean:
	rm -rf $(BUILD)
