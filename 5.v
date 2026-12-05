import os
import arrays

fn run(input int, op string) int {
	opr := op.runes()
	match op.len {
		1 { // single digit
			return input * 10 + op.int()
		}
		2 { // * or / digit
			return if op[0] == `*` {
				input * opr[1].str().int()
			} else {
				input / opr[1].str().int()
			}
		}
		3 { // oct
			return '${input:o}'.int()
		}
		4 { // bpsk and ->
			if op == 'bksp' {
				return input / 10
			} else {
				mut s := ''
				for dig in input.str().runes() {
					s += if dig == opr[0] {
						opr[3]
					} else {
						dig
					}
				}
				return s.int()
			}
		}
		else {
			return input
		}
	}
}

fn run_to_depth(val int, ops []string, mut values map[int]bool, depth int) {
	if depth == 0 {
		return
	}
	for op in ops {
		r := run(val, op)
		values[r] = true
		run_to_depth(r, ops, mut values, depth - 1)
	}
}

fn run_to_celing(val int, ops []string, mut values map[int]bool) {
	for op in ops {
		r := run(val, op)
		if r !in values && r < 10000 {
			values[r] = true
			run_to_celing(r, ops, mut values)
		}
	}
}

fn main() {
	line := os.read_lines('input')![0]
	ops := line.split(' ').map(|a| a[1..a.len - 1])
	mut values := map[int]bool{}
	run_to_depth(0, ops, mut values, 3)
	println(arrays.sum(values.keys()) or { 0 })

	values.clear()
	run_to_celing(0, ops, mut values)
	println(arrays.sum(values.keys()) or { 0 })
}
