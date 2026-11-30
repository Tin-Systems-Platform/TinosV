module keyboard

import arch.x86_64

const data_port = u16(0x60)
const status_port = u16(0x64)

__global extended_pending bool
__global pause_bytes_remaining u8

// poll_press returns a make code when the PS/2 controller has a key press
// waiting. Break codes and extended-key prefixes are ignored.
pub fn poll_press() ?u8 {
	status := x86_64.inb(status_port)
	if status & 1 == 0 {
		return none
	}
	code := x86_64.inb(data_port)
	if pause_bytes_remaining > 0 {
		pause_bytes_remaining--
		return none
	}
	if code == 0xe0 {
		extended_pending = true
		return none
	}
	if extended_pending {
		extended_pending = false
		return none
	}
	if code == 0xe1 {
		pause_bytes_remaining = 5
		return none
	}
	if code & 0x80 != 0 {
		return none
	}
	return code
}

// ascii_for returns lowercase ASCII for common Set 1 keys. Shift and keyboard
// layout handling are not implemented yet.
pub fn ascii_for(code u8) ?u8 {
	match code {
		0x02 { return u8(`1`) }
		0x03 { return u8(`2`) }
		0x04 { return u8(`3`) }
		0x05 { return u8(`4`) }
		0x06 { return u8(`5`) }
		0x07 { return u8(`6`) }
		0x08 { return u8(`7`) }
		0x09 { return u8(`8`) }
		0x0a { return u8(`9`) }
		0x0b { return u8(`0`) }
		0x0c { return u8(`-`) }
		0x10 { return u8(`q`) }
		0x11 { return u8(`w`) }
		0x12 { return u8(`e`) }
		0x13 { return u8(`r`) }
		0x14 { return u8(`t`) }
		0x15 { return u8(`y`) }
		0x16 { return u8(`u`) }
		0x17 { return u8(`i`) }
		0x18 { return u8(`o`) }
		0x19 { return u8(`p`) }
		0x1e { return u8(`a`) }
		0x1f { return u8(`s`) }
		0x20 { return u8(`d`) }
		0x21 { return u8(`f`) }
		0x22 { return u8(`g`) }
		0x23 { return u8(`h`) }
		0x24 { return u8(`j`) }
		0x25 { return u8(`k`) }
		0x26 { return u8(`l`) }
		0x27 { return u8(`;`) }
		0x2c { return u8(`z`) }
		0x2d { return u8(`x`) }
		0x2e { return u8(`c`) }
		0x2f { return u8(`v`) }
		0x30 { return u8(`b`) }
		0x31 { return u8(`n`) }
		0x32 { return u8(`m`) }
		0x33 { return u8(`,`) }
		0x34 { return u8(`.`) }
		0x39 { return u8(` `) }
		else { return none }
	}
}
