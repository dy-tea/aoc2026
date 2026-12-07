import os
import math

enum Kind {
	absolute
	relative
	between
}

struct Rule {
	kind Kind
	i    int
	j    int
	k    int
	dx   f64
	dy   f64
}

fn get_id(mut ids map[string]int, name string) int {
	if name in ids {
		return ids[name]
	}
	id := ids.len
	ids[name] = id
	return id
}

@[direct_array_access]
fn gauss(mut a [][]f64, n int) ([]f64, []f64) {
	m := a.len
	mut pivots := []int{}
	mut row := 0
	for col := 0; col < n && row < m; col++ {
		mut best := row
		mut bestv := math.abs(a[row][col])
		for r := row + 1; r < m; r++ {
			v := math.abs(a[r][col])
			if v > bestv {
				bestv = v
				best = r
			}
		}
		if bestv < 1e-9 {
			continue
		}
		if best != row {
			a[row], a[best] = a[best], a[row]
		}
		p := a[row][col]
		for c := 0; c <= n + 1; c++ {
			a[row][c] /= p
		}
		a[row][col] = 1.0
		for r := row + 1; r < m; r++ {
			f := a[r][col]
			if math.abs(f) < 1e-15 {
				continue
			}
			for c := 0; c <= n + 1; c++ {
				a[r][c] -= f * a[row][c]
			}
			a[r][col] = 0.0
		}
		pivots << col
		row++
	}
	mut xs := []f64{len: n}
	mut ys := []f64{len: n}
	for pi := pivots.len - 1; pi >= 0; pi-- {
		r := pi
		col := pivots[pi]
		mut sx := a[r][n]
		mut sy := a[r][n + 1]
		for c := col + 1; c < n; c++ {
			sx -= a[r][c] * xs[c]
			sy -= a[r][c] * ys[c]
		}
		xs[col] = sx
		ys[col] = sy
	}
	return xs, ys
}

lines := os.read_lines('input')!
mut rules := []Rule{}
mut ids := map[string]int{}

for line in lines {
	if line.contains(' is at ') {
		name := line.all_before(' is')
		coords := line.all_after('at ')
		sx, sy := coords.split_once(',')?
		rules << Rule{
			kind: .absolute
			i:    get_id(mut ids, name)
			dx:   f64(sx.int())
			dy:   f64(sy.int())
		}
	} else if line.contains(' between ') {
		name := line.all_before(' is')
		rest := line.all_after('between ')
		n1, n2 := rest.split_once(' and ')?
		rules << Rule{
			kind: .between
			i:    get_id(mut ids, name)
			j:    get_id(mut ids, n1)
			k:    get_id(mut ids, n2)
		}
	} else if line.contains(' from ') {
		name := line.all_before(' is')
		start := line.all_after('from ')
		off := line.find_between('is ', ' from')
		sx, sy := off.split_once(',')?
		rules << Rule{
			kind: .relative
			i:    get_id(mut ids, name)
			j:    get_id(mut ids, start)
			dx:   f64(sx.int())
			dy:   f64(sy.int())
		}
	}
}

n := ids.len
m := rules.len
mut a := [][]f64{len: m, init: []f64{len: n + 2}}

for r, rule in rules {
	match rule.kind {
		.absolute {
			a[r][rule.i] = 1.0
			a[r][n] = rule.dx
			a[r][n + 1] = rule.dy
		}
		.relative {
			a[r][rule.i] = 1.0
			a[r][rule.j] = -1.0
			a[r][n] = rule.dx
			a[r][n + 1] = rule.dy
		}
		.between {
			a[r][rule.i] = 2.0
			a[r][rule.j] = -1.0
			a[r][rule.k] = -1.0
		}
	}
}

xs, ys := gauss(mut a, n)

for name in ['SHOVEL', 'X'] {
	id := ids[name]
	println('${int(math.round(xs[id]))},${int(math.round(ys[id]))}')
}
