module x86_64

// Port I/O is limited to the x86_64 hardware layer. These instructions require
// ring 0 and are valid only for the kernel's x86_64 target.
@[inline]
pub fn inb(port u16) u8 {
	mut value := u8(0)
	asm amd64 {
		in al, dx
		; =a (value)
		; d (port)
	}
	return value
}

@[inline]
pub fn outb(port u16, value u8) {
	asm amd64 {
		out dx, al
		; ; a (value)
		  d (port)
	}
}
