import os
import math

@[direct_array_access]
fn gen_until_fit(seed string, size int, index int) string {
	if seed.len > size {
		return seed
	}
	step := index + 1
	append := seed[index..index + step].reverse()
	return gen_until_fit(seed + append, size, step)
}

fn next(x int, l int) int {
	f := int(math.floor((math.sqrt(8 * (x - l) + 1) - 1) / 2))
	return (f * f + 5 * f - 2 * x) / 2 + l
}

@[direct_array_access]
fn gen_pwd(seed string, start int, size int) string {
	sr := seed.runes()
	mut res := []rune{len: size}
	for i in 0 .. size {
		mut n := i + start
		for n >= seed.len {
			n = next(n, seed.len)
		}
		res[i] = sr[n]
	}
	return res.string()
}

lines := os.read_lines('input')!
if lines.len != 3 {
	return
}
seed := lines[0].after(': ')
pw_start := lines[1].after(': ').int()
pw_len := lines[2].after(': ').int()
pw_end := pw_start + pw_len

pw := gen_until_fit(seed, pw_end, 0)
println(pw[pw_start - 1..pw_end - 1])

println(gen_pwd(seed, pw_start + 100000000000000 - 1, pw_len))
