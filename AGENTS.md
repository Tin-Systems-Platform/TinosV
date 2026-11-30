# TinosV

TinosV is an experimental operating system written primarily in V (Vlang) 0.5.2.

Do not introduce unnecessary complexity, unsafe code, or undocumented dependencies. Preserve the existing architecture and design decisions unless there is a justified reason to change them.

## Structural Design

- The OS should be modular, allowing components to be maintained and updated independently.
- Core components should be separated into modules with clearly defined responsibilities.
- Keep the kernel lightweight and efficient.
- Security should be considered during development, with appropriate protections introduced as the OS matures.
- Design interfaces and APIs with usability and maintainability in mind.

## Development Guidelines

- Follow V language coding standards and best practices.
- Write clean, readable, and maintainable code.
- Use Git for version control.
- Test changes before committing them.
- All changes must compile successfully.
- Avoid unsafe code unless absolutely necessary and justified.
- Do not introduce C code unless absolutely necessary and justified.
- Do not invent V APIs, compiler flags, or language features.
- Verify compatibility with V 0.5.2 before using language features.
- Do not silently introduce external dependencies.
- Do not use placeholder implementations while claiming functionality is complete.
- Preserve existing project architecture and avoid unnecessary rewrites.

## Kernel Development

- Keep architecture-specific implementations separate from architecture-independent kernel code.
- Avoid dependencies on hosted operating system functionality.
- Do not assume that standard V runtime functionality is available in a freestanding kernel environment.
- Hardware access must be implemented carefully and documented.
- Memory management must be designed with kernel requirements in mind.
- Document unsupported hardware and incomplete functionality.

## Bootloader

TinosV uses the Limine bootloader.

- Follow the official Limine boot protocol.
- Use documented Limine request structures and boot information.
- Do not assume that other bootloaders are supported.
- Any alternative bootloader requires explicit compatibility work and testing.

## Documentation

- Document public APIs and important kernel components.
- Keep documentation synchronized with implementation.
- Document architectural decisions when they affect future development.
- Clearly distinguish implemented, experimental, and planned functionality.

## Build and Testing

- The primary development environment is WSL2 (Ubuntu).
- Use the project's established build scripts and toolchain.
- Verify that generated kernel binaries are valid before attempting to boot them.
- Use QEMU for initial boot and functionality testing.
- Never claim successful boot or hardware functionality without actually testing it.