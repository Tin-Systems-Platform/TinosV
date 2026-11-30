module shell

import drivers
import drivers.keyboard

const line_capacity = 100

// run starts the polling command loop.
pub fn run() {
	mut line := [line_capacity]u8{}
	mut line_length := 0
	drivers.write('Type help for commands.\n')
	write_prompt()
	for {
		if scan_code := keyboard.poll_press() {
			if scan_code == 0x1c {
				drivers.write_character(u8(`\n`))
				execute(line, line_length)
				line_length = 0
				write_prompt()
			} else if scan_code == 0x0e {
				if line_length > 0 {
					line_length--
					drivers.erase_last_character()
				}
			} else if character := keyboard.ascii_for(scan_code) {
				if line_length < line_capacity {
					line[line_length] = character
					line_length++
					drivers.write_character(character)
				}
			}
		}
	}
}

fn write_prompt() {
	drivers.write('> ')
}

fn execute(line [line_capacity]u8, length int) {
	if command_is(line, length, 'help') {
		drivers.write('help clear echo ver\n')
	} else if command_is(line, length, 'clear') {
		drivers.clear()
	} else if command_is(line, length, 'echo') {
		drivers.write_character(u8(`\n`))
	} else if command_is(line, length, 'ver') {
		drivers.write('TinosV 0.1\n')
		drivers.write('Copyright (C) 2026 TinosV Developers\n')
		drivers.write('Powered by Vlang 0.5.2\n')
	}
	 else if length >= 5 && line[0] == u8(`e`) && line[1] == u8(`c`) && line[2] == u8(`h`)
		&& line[3] == u8(`o`) && line[4] == u8(` `) {
		for i in 5 .. length {
			drivers.write_character(line[i])
		}
		drivers.write_character(u8(`\n`))
	} else if length > 0 {
		drivers.write('?\n')
	}
}

fn command_is(line [line_capacity]u8, length int, word string) bool {
	if length != word.len {
		return false
	}
	for i in 0 .. length {
		if line[i] != word[i] {
			return false
		}
	}
	return true
}
