module commands

import drivers

pub fn help() {
    drivers.write('help - Displays this help message\n')
    drivers.write('clear - Clears the screen\n')
    drivers.write('echo <message> - Prints the specified message\n')
    drivers.write('ver - Displays version information\n')
}