module builtin

// V's freestanding startup creates a few small strings and interface values.
// This fixed bump heap supports bootstrap without depending on an OS allocator.
const heap_capacity = 1024 * 1024

__global (
	heap      [heap_capacity]u8
	heap_used usize
)

@[export: 'malloc']
fn __malloc(size usize) voidptr {
	if size == 0 || size > heap_capacity - heap_used {
		return unsafe { nil }
	}
	aligned_size := (size + 15) & ~usize(15)
	if aligned_size > heap_capacity - heap_used {
		return unsafe { nil }
	}
	unsafe {
		result := voidptr(&heap[heap_used])
		heap_used += aligned_size
		return result
	}
}

@[export: 'free']
fn __free(_ voidptr) {}

@[export: 'calloc']
fn __calloc(count usize, size usize) voidptr {
	if size != 0 && count > heap_capacity / size {
		return unsafe { nil }
	}
	bytes := count * size
	ptr := __malloc(bytes)
	if ptr != unsafe { nil } {
		memset(ptr, 0, bytes)
	}
	return ptr
}

fn realloc(_ voidptr, size usize) voidptr {
	return __malloc(size)
}

@[export: 'memcpy']
fn memcpy(dest voidptr, const_src voidptr, n usize) voidptr {
	unsafe {
		for i in 0 .. int(n) {
			(&u8(dest))[i] = (&u8(const_src))[i]
		}
	}
	return dest
}

@[export: 'memmove']
fn memmove(dest voidptr, const_src voidptr, n usize) voidptr {
	unsafe {
		if usize(dest) <= usize(const_src) {
			for i in 0 .. int(n) {
				(&u8(dest))[i] = (&u8(const_src))[i]
			}
		} else {
			for i := int(n) - 1; i >= 0; i-- {
				(&u8(dest))[i] = (&u8(const_src))[i]
			}
		}
	}
	return dest
}

@[export: 'memcmp']
fn memcmp(const_a voidptr, const_b voidptr, n usize) int {
	unsafe {
		for i in 0 .. int(n) {
			a := (&u8(const_a))[i]
			b := (&u8(const_b))[i]
			if a != b {
				return int(a) - int(b)
			}
		}
	}
	return 0
}

@[export: 'memset']
fn memset(dest voidptr, value int, n usize) voidptr {
	unsafe {
		for i in 0 .. int(n) {
			(&u8(dest))[i] = u8(value)
		}
	}
	return dest
}

@[export: 'exit']
@[noreturn]
fn __exit(_ int) {
	for {}
}

@[export: 'strlen']
fn strlen(const_s &char) usize {
	mut length := usize(0)
	unsafe {
		for const_s[length] != 0 {
			length++
		}
	}
	return length
}

pub fn bare_print(_ &u8, _ u64) {}

pub fn bare_eprint(_ &u8, _ u64) {}

fn bare_backtrace() string {
	return ''
}

@[noreturn]
fn bare_panic(_ string) {
	for {}
}
