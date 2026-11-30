# TinosV

TinosV is an experimental x86_64 operating system written primarily in V 0.5.2. Its initial kernel boots through the Limine BIOS boot protocol and starts a small interactive shell on a 32-bit RGB framebuffer.

## Current features

- Limine framebuffer initialization and a small bitmap text console.
- `Welcome to TinosV!` startup message.
- Polling driver for the legacy PS/2 keyboard using Set 1 scan codes.
- Minimal command loop with `help`, `clear`, and `echo` commands.
- Hardware-specific x86_64 and driver modules kept separate from the shell.

The shell accepts lowercase letters, digits, space, hyphen, semicolon, comma, and period. Shift, Caps Lock, keyboard layouts, extended keys, and USB keyboards are not supported. Input is limited to 100 characters. The keyboard driver expects an emulated PS/2 controller, such as QEMU's standard x86 machine. The framebuffer console currently supports 32-bit RGB framebuffers.

The kernel uses custom freestanding V builtins and a fixed 1 MiB bump heap for V runtime initialization. Freed memory is not reused. The shell and drivers are experimental; there is no filesystem, process management, or persistent command history.

## Build requirements

- V 0.5.2
- Limine BIOS files: `limine-bios.sys` and `limine-bios-cd.bin`
- Clang (or a compatible C compiler driver), `xorriso`, and GNU Make
- QEMU x86_64 for boot testing

Build the BIOS-bootable ISO with:

```sh
make V=/path/to/v LIMINE_DATA=/path/to/limine
```

`V` defaults to `v` on `PATH`, and `LIMINE_DATA` defaults to `/usr/local/share/limine`. For example, when V is installed at `/home/dev/v/v`:

```sh
make V=/home/dev/v/v
```

Run the ISO with QEMU:

```sh
qemu-system-x86_64 -M q35 -m 256M -cdrom build/TinosV.iso -boot d
```

The project also provides `make run` for launching QEMU with the built ISO. Remove generated files with `make clean`.

## Shell commands

- `help` prints the supported commands.
- `clear` clears the framebuffer console.
- `ver` prints the version and copyright information.
- `echo <text>` prints the supplied text.

Unknown non-empty commands print `?`.

## Source layout

- `boot/limine_requests.S` — Limine request records and the small ABI bridge for boot responses.
- `src/arch/x86_64/` — x86_64 hardware access.
- `src/drivers/` — framebuffer and PS/2 keyboard drivers.
- `src/shell/` — command input and dispatch.
- `src/main.v` — kernel initialization and shell entry point.
- `builtin/output.v` — freestanding runtime output support.

This is an early kernel. Hardware support and kernel services beyond the features listed above remain incomplete.

## Notes

- This project is primarily a proof of concept (POC).
- The kernel is experimental and is not intended for production use.
- Parts of the codebase are AI-generated and may contain errors or unexpected behavior. Please report any issues you encounter.
- This project is under active development. Features, APIs, and internal architecture may change significantly over time.
- Contributions, suggestions, and constructive feedback are welcome.