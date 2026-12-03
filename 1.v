import os

struct KV {
	k string
	v int
}

fn main() {
	lines := os.read_lines('input')!
	mut occ := map[string]int{}
	for line in lines {
		occ[line]++
	}
	mut occs := []KV{}
	for k, v in occ {
		occs << KV{ k: k, v: v }
	}
	occs.sort(a.v > b.v)
	println(occs[0].k.int() * occs[1].k.int() * occs[2].k.int())
	println(occs.pop().k.int() * occs.pop().k.int() * occs.pop().k.int())
}
