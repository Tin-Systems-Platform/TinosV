module main

import drivers
import shell

fn main() {
	drivers.initialize()
	drivers.write('Welcome to TinosV!\n')
	shell.run()
}
