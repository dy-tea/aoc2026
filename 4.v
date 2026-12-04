import os

fn chunk(s string, z int) []string {
	mut result := []string{}
	mut sc := s.runes()
	for sc.len > 0 {
		mut it := ''
		for _ in 0 .. z {
			if sc.len == 0 {
				break
			}
			it += sc.pop_left()
		}
		result << it
	}
	return result
}

fn min_patt(line string) int {
	mut sum := 0
	ll := line.len
	next_size: for size in 1 .. ll + 1 {
		chunks := chunk(line, size)
		cl := chunks.len
		if cl == 1 {
			// no smaller pattern than full line
			sum += ll
			break
		}
		// build patt
		mut patt := chunks[0].runes()
		for i in 1 .. cl {
			for j, ch in chunks[i] {
				if ch == `?` {
					continue
				}
				if patt[j] == `?` && ch != `?` {
					patt[j] = ch
					continue
				}
				if patt[j] != ch {
					continue next_size
				}
			}
		}
		// test patt
		for chunk in chunks {
			for i, ch in chunk {
				if patt[i] == `?` || ch == `?` {
					continue
				}
				if patt[i] != ch {
					continue next_size
				}
			}
		}
		sum += patt.len
		break
	}
	return sum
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
