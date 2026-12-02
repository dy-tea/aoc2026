import os

fn run(line string) int {
	pattern := {
		`r`: 1,
		`o`: 2,
		`y`: 3,
		`g`: 4,
		`b`: 5,
		`v`: 6
	}
	mut pos := `r`
	mut sum := 0
	for c in line {
		curr := pattern[pos]
		dest := pattern[c]
		sum += if curr < dest {
			dest - curr
		} else {
			6 - curr + dest
		}
		pos = c
	}
	return sum
}

fn main() {
	line := os.read_lines('input')![0]
	println(run(line))

	mut pool := line.runes()
	mut sorted := []rune{}
	for best in [`r`, `v`, `b`, `g`, `y`, `o`] {
		mut pool2 := []rune{}
		for c in pool {
			if c == best {
				sorted << c
			} else {
				pool2 << c
			}
		}
		unsafe {
			pool = pool2
		}
	}
	println(run(sorted.string()))
}
