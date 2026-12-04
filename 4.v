import os

@[direct_array_access]
fn min_patt(line string) int {
	n := line.len
	if n == 0 {
		return 0
	}
	mut patt := []u8{len: n}
	for size in 1 .. n {
		for j in 0 .. size {
			patt[j] = line[j]
		}
		mut ok := true
		mut j := 0
		for i in size .. n {
			ch := line[i]
			p := patt[j]
			if ch != `?` {
				if p == `?` {
					patt[j] = ch
				} else if p != ch {
					ok = false
					break
				}
			}
			j++
			if j == size {
				j = 0
			}
		}
		if ok {
			return size
		}
	}
	return n
}

fn main() {
	lines := os.read_lines('input')!
	mut sum := 0
	for line in lines {
		sum += min_patt(line)
	}
	println(sum)
	println(min_patt(lines.join('')))
}
