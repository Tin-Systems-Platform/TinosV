module drivers

@[c_extern]
fn C.limine_get_framebuffer(info &u64)

const background = u32(0x00101828)
const foreground = u32(0x00e8edf2)
const font_scale = 2
const font_width = 5
const font_height = 7

__global (
	framebuffer_address u64
	framebuffer_pitch   u64
	framebuffer_width   u64
	framebuffer_height  u64
	cursor_x            u64
	cursor_y            u64
)

// Initialize the RGB framebuffer requested through Limine. The renderer uses
// a small built-in 5x7 font and requires 32-bit pixels.
pub fn initialize() {
	mut info := [5]u64{}
	unsafe {
		C.limine_get_framebuffer(&info[0])
	}
	framebuffer_address = info[0]
	framebuffer_width = info[1]
	framebuffer_height = info[2]
	framebuffer_pitch = info[3]
	cursor_x = 0
	cursor_y = 0
	if framebuffer_address == 0 || info[4] != 32 || framebuffer_width == 0
		|| framebuffer_height == 0 || framebuffer_pitch < framebuffer_width * 4 {
		return
	}
	clear()
}

// Clear the framebuffer and reset the text cursor.
pub fn clear() {
	cursor_x = 0
	cursor_y = 0
	if framebuffer_address == 0 {
		return
	}
	for y in u64(0) .. framebuffer_height {
		for x in u64(0) .. framebuffer_width {
			put_pixel(x, y, background)
		}
	}
}

pub fn write(text string) {
	for i in 0 .. text.len {
		write_byte(text[i])
	}
}

pub fn write_hex_byte(value u8) {
	write_byte(hex_digit(value >> 4))
	write_byte(hex_digit(value & 0x0f))
}

// Write one ASCII character to the framebuffer console.
pub fn write_character(character u8) {
	write_byte(character)
}

// Erase the most recently written character on the current line.
pub fn erase_last_character() {
	cell_width := u64((font_width + 1) * font_scale)
	if framebuffer_address == 0 || cursor_x < cell_width {
		return
	}
	cursor_x -= cell_width
	for y in 0 .. font_height * font_scale {
		for x in 0 .. font_width * font_scale {
			put_pixel(cursor_x + u64(x), cursor_y + u64(y), background)
		}
	}
}

fn hex_digit(value u8) u8 {
	return if value < 10 { value + u8(`0`) } else { value - 10 + u8(`A`) }
}

fn write_byte(value u8) {
	if framebuffer_address == 0 {
		return
	}
	if value == u8(`\n`) {
		cursor_x = 0
		cursor_y += u64((font_height + 2) * font_scale)
	} else {
		draw_character(value, cursor_x, cursor_y)
		cursor_x += u64((font_width + 1) * font_scale)
		if cursor_x + u64(font_width * font_scale) > framebuffer_width {
			cursor_x = 0
			cursor_y += u64((font_height + 2) * font_scale)
		}
	}
	if cursor_y + u64((font_height + 2) * font_scale) > framebuffer_height {
		cursor_y = 0
	}
}

fn draw_character(value u8, x u64, y u64) {
	for row in 0 .. font_height {
		bits := glyph_row(value, row)
		for column in 0 .. font_width {
			if bits & (u8(1) << u8(font_width - column - 1)) != 0 {
				for dy in 0 .. font_scale {
					for dx in 0 .. font_scale {
						put_pixel(x + u64(column * font_scale + dx),
							y + u64(row * font_scale + dy), foreground)
					}
				}
			}
		}
	}
}

fn glyph_row(character u8, row int) u8 {
	if character == u8(`A`) {
		if row == 0 { return 14 }
		if row == 1 { return 17 }
		if row == 2 { return 17 }
		if row == 3 { return 31 }
		if row == 4 { return 17 }
		if row == 5 { return 17 }
		return 17
	}
	if character == u8(`B`) {
		if row == 0 { return 30 }
		if row == 1 { return 17 }
		if row == 2 { return 17 }
		if row == 3 { return 30 }
		if row == 4 { return 17 }
		if row == 5 { return 17 }
		return 30
	}
	if character == u8(`C`) {
		if row == 0 { return 14 }
		if row == 1 { return 17 }
		if row == 2 { return 16 }
		if row == 3 { return 16 }
		if row == 4 { return 16 }
		if row == 5 { return 17 }
		return 14
	}
	if character == u8(`D`) {
		if row == 0 { return 30 }
		if row == 1 { return 17 }
		if row == 2 { return 17 }
		if row == 3 { return 17 }
		if row == 4 { return 17 }
		if row == 5 { return 17 }
		return 30
	}
	if character == u8(`E`) {
		if row == 0 { return 31 }
		if row == 1 { return 16 }
		if row == 2 { return 16 }
		if row == 3 { return 30 }
		if row == 4 { return 16 }
		if row == 5 { return 16 }
		return 31
	}
	if character == u8(`F`) {
		if row == 0 { return 31 }
		if row == 1 { return 16 }
		if row == 2 { return 16 }
		if row == 3 { return 30 }
		if row == 4 { return 16 }
		if row == 5 { return 16 }
		return 16
	}
	if character == u8(`I`) {
		if row == 0 { return 14 }
		if row == 1 { return 4 }
		if row == 2 { return 4 }
		if row == 3 { return 4 }
		if row == 4 { return 4 }
		if row == 5 { return 4 }
		return 14
	}
	if character == u8(`K`) {
		if row == 0 { return 17 }
		if row == 1 { return 18 }
		if row == 2 { return 20 }
		if row == 3 { return 24 }
		if row == 4 { return 20 }
		if row == 5 { return 18 }
		return 17
	}
	if character == u8(`L`) {
		if row == 0 { return 16 }
		if row == 1 { return 16 }
		if row == 2 { return 16 }
		if row == 3 { return 16 }
		if row == 4 { return 16 }
		if row == 5 { return 16 }
		return 31
	}
	if character == u8(`M`) {
		if row == 0 { return 17 }
		if row == 1 { return 27 }
		if row == 2 { return 21 }
		if row == 3 { return 21 }
		if row == 4 { return 17 }
		if row == 5 { return 17 }
		return 17
	}
	if character == u8(`N`) {
		if row == 0 { return 17 }
		if row == 1 { return 25 }
		if row == 2 { return 21 }
		if row == 3 { return 19 }
		if row == 4 { return 17 }
		if row == 5 { return 17 }
		return 17
	}
	if character == u8(`O`) {
		if row == 0 { return 14 }
		if row == 1 { return 17 }
		if row == 2 { return 17 }
		if row == 3 { return 17 }
		if row == 4 { return 17 }
		if row == 5 { return 17 }
		return 14
	}
	if character == u8(`P`) {
		if row == 0 { return 30 }
		if row == 1 { return 17 }
		if row == 2 { return 17 }
		if row == 3 { return 30 }
		if row == 4 { return 16 }
		if row == 5 { return 16 }
		return 16
	}
	if character == u8(`R`) {
		if row == 0 { return 30 }
		if row == 1 { return 17 }
		if row == 2 { return 17 }
		if row == 3 { return 30 }
		if row == 4 { return 20 }
		if row == 5 { return 18 }
		return 17
	}
	if character == u8(`S`) {
		if row == 0 { return 15 }
		if row == 1 { return 16 }
		if row == 2 { return 16 }
		if row == 3 { return 14 }
		if row == 4 { return 1 }
		if row == 5 { return 1 }
		return 30
	}
	if character == u8(`T`) {
		if row == 0 { return 31 }
		if row == 1 { return 4 }
		if row == 2 { return 4 }
		if row == 3 { return 4 }
		if row == 4 { return 4 }
		if row == 5 { return 4 }
		return 4
	}
	if character == u8(`V`) {
		if row == 0 { return 17 }
		if row == 1 { return 17 }
		if row == 2 { return 17 }
		if row == 3 { return 17 }
		if row == 4 { return 17 }
		if row == 5 { return 10 }
		return 4
	}
	if character == u8(`W`) {
		if row == 0 { return 17 }
		if row == 1 { return 17 }
		if row == 2 { return 17 }
		if row == 3 { return 21 }
		if row == 4 { return 21 }
		if row == 5 { return 21 }
		return 10
	}
	if character == u8(`X`) {
		if row == 0 { return 17 }
		if row == 1 { return 17 }
		if row == 2 { return 10 }
		if row == 3 { return 4 }
		if row == 4 { return 10 }
		if row == 5 { return 17 }
		return 17
	}
	if character == u8(`Y`) {
		if row == 0 { return 17 }
		if row == 1 { return 17 }
		if row == 2 { return 10 }
		if row == 3 { return 4 }
		if row == 4 { return 4 }
		if row == 5 { return 4 }
		return 4
	}
	if character == u8(`0`) {
		if row == 0 { return 14 }
		if row == 1 { return 17 }
		if row == 2 { return 19 }
		if row == 3 { return 21 }
		if row == 4 { return 25 }
		if row == 5 { return 17 }
		return 14
	}
	if character == u8(`1`) {
		if row == 0 { return 4 }
		if row == 1 { return 12 }
		if row == 2 { return 4 }
		if row == 3 { return 4 }
		if row == 4 { return 4 }
		if row == 5 { return 4 }
		return 14
	}
	if character == u8(`2`) {
		if row == 0 { return 14 }
		if row == 1 { return 17 }
		if row == 2 { return 1 }
		if row == 3 { return 2 }
		if row == 4 { return 4 }
		if row == 5 { return 8 }
		return 31
	}
	if character == u8(`3`) {
		if row == 0 { return 30 }
		if row == 1 { return 1 }
		if row == 2 { return 1 }
		if row == 3 { return 14 }
		if row == 4 { return 1 }
		if row == 5 { return 1 }
		return 30
	}
	if character == u8(`4`) {
		if row == 0 { return 2 }
		if row == 1 { return 6 }
		if row == 2 { return 10 }
		if row == 3 { return 18 }
		if row == 4 { return 31 }
		if row == 5 { return 2 }
		return 2
	}
	if character == u8(`5`) {
		if row == 0 { return 31 }
		if row == 1 { return 16 }
		if row == 2 { return 16 }
		if row == 3 { return 30 }
		if row == 4 { return 1 }
		if row == 5 { return 1 }
		return 30
	}
	if character == u8(`6`) {
		if row == 0 { return 14 }
		if row == 1 { return 16 }
		if row == 2 { return 16 }
		if row == 3 { return 30 }
		if row == 4 { return 17 }
		if row == 5 { return 17 }
		return 14
	}
	if character == u8(`7`) {
		if row == 0 { return 31 }
		if row == 1 { return 1 }
		if row == 2 { return 2 }
		if row == 3 { return 4 }
		if row == 4 { return 8 }
		if row == 5 { return 8 }
		return 8
	}
	if character == u8(`8`) {
		if row == 0 { return 14 }
		if row == 1 { return 17 }
		if row == 2 { return 17 }
		if row == 3 { return 14 }
		if row == 4 { return 17 }
		if row == 5 { return 17 }
		return 14
	}
	if character == u8(`9`) {
		if row == 0 { return 14 }
		if row == 1 { return 17 }
		if row == 2 { return 17 }
		if row == 3 { return 15 }
		if row == 4 { return 1 }
		if row == 5 { return 1 }
		return 14
	}
	if character == u8(`:`) {
		if row == 0 { return 0 }
		if row == 1 { return 4 }
		if row == 2 { return 4 }
		if row == 3 { return 0 }
		if row == 4 { return 4 }
		if row == 5 { return 4 }
		return 0
	}
	if character == u8(`!`) {
		if row == 0 { return 4 }
		if row == 1 { return 4 }
		if row == 2 { return 4 }
		if row == 3 { return 4 }
		if row == 4 { return 4 }
		if row == 5 { return 0 }
		return 4
	}
	if character == u8(`e`) {
		if row == 0 { return 0 }
		if row == 1 { return 14 }
		if row == 2 { return 17 }
		if row == 3 { return 31 }
		if row == 4 { return 16 }
		if row == 5 { return 17 }
		return 14
	}
	if character == u8(`l`) {
		if row == 0 { return 12 }
		if row == 1 { return 4 }
		if row == 2 { return 4 }
		if row == 3 { return 4 }
		if row == 4 { return 4 }
		if row == 5 { return 4 }
		return 14
	}
	if character == u8(`c`) {
		if row == 0 { return 0 }
		if row == 1 { return 14 }
		if row == 2 { return 17 }
		if row == 3 { return 16 }
		if row == 4 { return 16 }
		if row == 5 { return 17 }
		return 14
	}
	if character == u8(`o`) {
		if row == 0 { return 0 }
		if row == 1 { return 14 }
		if row == 2 { return 17 }
		if row == 3 { return 17 }
		if row == 4 { return 17 }
		if row == 5 { return 17 }
		return 14
	}
	if character == u8(`m`) {
		if row == 0 { return 0 }
		if row == 1 { return 26 }
		if row == 2 { return 21 }
		if row == 3 { return 21 }
		if row == 4 { return 21 }
		if row == 5 { return 21 }
		return 21
	}
	if character == u8(`t`) {
		if row == 0 { return 4 }
		if row == 1 { return 14 }
		if row == 2 { return 4 }
		if row == 3 { return 4 }
		if row == 4 { return 4 }
		if row == 5 { return 4 }
		return 3
	}
	if character == u8(`i`) {
		if row == 0 { return 4 }
		if row == 1 { return 0 }
		if row == 2 { return 12 }
		if row == 3 { return 4 }
		if row == 4 { return 4 }
		if row == 5 { return 4 }
		return 14
	}
	if character == u8(`n`) {
		if row == 0 { return 0 }
		if row == 1 { return 30 }
		if row == 2 { return 17 }
		if row == 3 { return 17 }
		if row == 4 { return 17 }
		if row == 5 { return 17 }
		return 17
	}
	if character == u8(`s`) {
		if row == 0 { return 0 }
		if row == 1 { return 15 }
		if row == 2 { return 16 }
		if row == 3 { return 14 }
		if row == 4 { return 1 }
		if row == 5 { return 1 }
		return 30
	}
	if character == u8(`v`) {
		if row == 0 { return 0 }
		if row == 1 { return 17 }
		if row == 2 { return 17 }
		if row == 3 { return 17 }
		if row == 4 { return 17 }
		if row == 5 { return 10 }
		return 4
	}
	if character == u8(`k`) {
		if row == 0 { return 16 }
		if row == 1 { return 16 }
		if row == 2 { return 18 }
		if row == 3 { return 20 }
		if row == 4 { return 24 }
		if row == 5 { return 20 }
		return 18
	}
	if character == u8(`y`) {
		if row == 0 { return 0 }
		if row == 1 { return 17 }
		if row == 2 { return 17 }
		if row == 3 { return 17 }
		if row == 4 { return 15 }
		if row == 5 { return 1 }
		return 14
	}
	if character == u8(`p`) {
		if row == 0 { return 0 }
		if row == 1 { return 30 }
		if row == 2 { return 17 }
		if row == 3 { return 17 }
		if row == 4 { return 30 }
		if row == 5 { return 16 }
		return 16
	}
	if character == u8(`r`) {
		if row == 0 { return 0 }
		if row == 1 { return 22 }
		if row == 2 { return 25 }
		if row == 3 { return 16 }
		if row == 4 { return 16 }
		if row == 5 { return 16 }
		return 16
	}
	if character == u8(`d`) {
		if row == 0 { return 1 }
		if row == 1 { return 1 }
		if row == 2 { return 15 }
		if row == 3 { return 17 }
		if row == 4 { return 17 }
		if row == 5 { return 17 }
		return 15
	}
	if character == u8(`x`) {
		if row == 0 { return 0 }
		if row == 1 { return 17 }
		if row == 2 { return 10 }
		if row == 3 { return 4 }
		if row == 4 { return 10 }
		if row == 5 { return 17 }
		return 17
	}
	if character == u8(`a`) {
		if row == 0 { return 0 }
		if row == 1 { return 14 }
		if row == 2 { return 1 }
		if row == 3 { return 15 }
		if row == 4 { return 17 }
		if row == 5 { return 19 }
		return 13
	}
	if character == u8(`b`) {
		if row == 0 { return 16 }
		if row == 1 { return 16 }
		if row == 2 { return 30 }
		if row == 3 { return 17 }
		if row == 4 { return 17 }
		if row == 5 { return 17 }
		return 30
	}
	if character == u8(`f`) {
		if row == 0 { return 6 }
		if row == 1 { return 8 }
		if row == 2 { return 30 }
		if row == 3 { return 8 }
		if row == 4 { return 8 }
		if row == 5 { return 8 }
		return 8
	}
	if character == u8(`g`) {
		if row == 0 { return 0 }
		if row == 1 { return 15 }
		if row == 2 { return 17 }
		if row == 3 { return 17 }
		if row == 4 { return 15 }
		if row == 5 { return 1 }
		return 14
	}
	if character == u8(`h`) {
		if row == 0 { return 16 }
		if row == 1 { return 16 }
		if row == 2 { return 30 }
		if row == 3 { return 17 }
		if row == 4 { return 17 }
		if row == 5 { return 17 }
		return 17
	}
	if character == u8(`j`) {
		if row == 0 { return 2 }
		if row == 1 { return 0 }
		if row == 2 { return 6 }
		if row == 3 { return 2 }
		if row == 4 { return 2 }
		if row == 5 { return 18 }
		return 12
	}
	if character == u8(`q`) {
		if row == 0 { return 0 }
		if row == 1 { return 15 }
		if row == 2 { return 17 }
		if row == 3 { return 17 }
		if row == 4 { return 15 }
		if row == 5 { return 1 }
		return 1
	}
	if character == u8(`u`) {
		if row == 0 { return 0 }
		if row == 1 { return 17 }
		if row == 2 { return 17 }
		if row == 3 { return 17 }
		if row == 4 { return 17 }
		if row == 5 { return 19 }
		return 13
	}
	if character == u8(`w`) {
		if row == 0 { return 0 }
		if row == 1 { return 17 }
		if row == 2 { return 17 }
		if row == 3 { return 21 }
		if row == 4 { return 21 }
		if row == 5 { return 21 }
		return 10
	}
	if character == u8(`z`) {
		if row == 0 { return 0 }
		if row == 1 { return 31 }
		if row == 2 { return 2 }
		if row == 3 { return 4 }
		if row == 4 { return 8 }
		if row == 5 { return 16 }
		return 31
	}
	if character == u8(`<`) {
		if row == 0 { return 1 }
		if row == 1 { return 2 }
		if row == 2 { return 4 }
		if row == 3 { return 8 }
		if row == 4 { return 4 }
		if row == 5 { return 2 }
		return 1
	}
	if character == u8(`>`) {
		if row == 0 { return 16 }
		if row == 1 { return 8 }
		if row == 2 { return 4 }
		if row == 3 { return 2 }
		if row == 4 { return 4 }
		if row == 5 { return 8 }
		return 16
	}
	if character == u8(`?`) {
		if row == 0 { return 14 }
		if row == 1 { return 17 }
		if row == 2 { return 1 }
		if row == 3 { return 2 }
		if row == 4 { return 4 }
		if row == 5 { return 0 }
		return 4
	}
	if character == u8(`.`) {
		if row == 0 { return 0 }
		if row == 1 { return 0 }
		if row == 2 { return 0 }
		if row == 3 { return 0 }
		if row == 4 { return 0 }
		if row == 5 { return 0 }
		return 4
	}
	if character == u8(`,`) {
		if row == 0 { return 0 }
		if row == 1 { return 0 }
		if row == 2 { return 0 }
		if row == 3 { return 0 }
		if row == 4 { return 4 }
		if row == 5 { return 4 }
		return 8
	}
	if character == u8(`-`) {
		if row == 0 { return 0 }
		if row == 1 { return 0 }
		if row == 2 { return 0 }
		if row == 3 { return 14 }
		if row == 4 { return 0 }
		if row == 5 { return 0 }
		return 0
	}
	if character == u8(`;`) {
		if row == 0 { return 0 }
		if row == 1 { return 4 }
		if row == 2 { return 4 }
		if row == 3 { return 0 }
		if row == 4 { return 4 }
		if row == 5 { return 4 }
		return 8
	}
	return 0
}

fn put_pixel(x u64, y u64, color u32) {
	if x >= framebuffer_width || y >= framebuffer_height {
		return
	}
	address := usize(framebuffer_address + y * framebuffer_pitch + x * 4)
	unsafe {
		*(&u32(address)) = color
	}
}
