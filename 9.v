import os

fn print_grid(grid [][]rune) {
	for row in grid {
		for r in row {
			pretty := match r {
				`-` { `─` }
				`|` { `│` }
				`F` { `┌` }
				`L` { `└` }
				`J` { `┘` }
				`7` { `┐` }
				`#` { `█` }
				else { r }
			}
			print(pretty)
		}
		println('')
	}
}

fn printing_time(grid [][]rune) int {
	base_printing_times := {
		`|`: 2
		`-`: 3
		`F`: 5
		`7`: 7
		`L`: 11
		`J`: 13
	}
	mut sum := 0
	for i in 0 .. grid.len {
		for j in 0 .. grid[i].len {
			base := base_printing_times[grid[i][j]] or { continue }
			factor := 1 + i + j * 1000
			sum += base * factor
		}
	}
	return sum
}

fn repair(grid [][]rune) [][]rune {
	mut ngrid := grid.clone()
	mut changed := true
	for changed {
		changed = false
		for i in 0 .. ngrid.len {
			for j in 0 .. ngrid[i].len {
				if ngrid[i][j] == `.` {
					wall_up := i == 0 || ngrid[i - 1][j] in [`#`, `-`, `L`, `J`]
					wall_down := i + 1 == grid.len || ngrid[i + 1][j] in [`#`, `-`, `F`, `7`]
					wall_left := j == 0 || ngrid[i][j - 1] in [`#`, `|`, `J`, `7`]
					wall_right := j + 1 == grid[i].len || ngrid[i][j + 1] in [`#`, `|`, `F`, `L`]
					conn_up := i > 0 && ngrid[i - 1][j] in [`|`, `F`, `7`]
					conn_down := i + 1 < grid.len && ngrid[i + 1][j] in [`|`, `J`, `L`]
					conn_right := j + 1 < grid[i].len && ngrid[i][j + 1] in [`-`, `J`, `7`]
					conn_left := j > 0 && ngrid[i][j - 1] in [`-`, `F`, `L`]
					empty_up := i > 0 && ngrid[i - 1][j] == `.`
					empty_down := i + 1 < grid.len && ngrid[i + 1][j] == `.`
					empty_left := j > 0 && ngrid[i][j - 1] == `.`
					empty_right := j + 1 < grid.len && ngrid[i][j + 1] == `.`

					if (wall_up && (conn_down || empty_down) && wall_left && (conn_right || empty_right)) || (conn_down && conn_right && !conn_left && !conn_up) {
						ngrid[i][j] = `F`
						changed = true
						continue
					}

					if (wall_up && (conn_down || empty_down) && wall_right && (conn_left || empty_left)) || (conn_down && conn_left && !conn_up && !conn_right) {
						ngrid[i][j] = `7`
						changed = true
						continue
					}

					if (wall_down && (conn_up || empty_up) && wall_left && (conn_right || empty_right)) || (conn_up && conn_right && !conn_left && !conn_down) {
						ngrid[i][j] = `L`
						changed = true
						continue
					}

					if (wall_down && (conn_up || empty_up) && wall_right && (conn_left || empty_left)) || (conn_up && conn_left && !conn_down && !conn_right) {
						ngrid[i][j] = `J`
						changed = true
						continue
					}

					if (conn_left && conn_right && !conn_down && !conn_up) || (((conn_left && empty_right) || (conn_right && empty_left) || (empty_left && empty_right)) && wall_down && wall_up) {
						ngrid[i][j] = `-`
						changed = true
						continue
					}

					if (conn_down && conn_up && !conn_left && !conn_right) || (((conn_down && empty_up) || (conn_up && empty_down) || (empty_down && empty_up)) && wall_left && wall_right) {
						ngrid[i][j] = `|`
						changed = true
						continue
					}
				}
			}
		}
	}
	return ngrid
}

enum Direction {
	right
	down
	left
	up
}

fn has_exit(ch rune, d Direction) bool {
	return match d {
		.right { ch in [`-`, `F`, `L`] }
		.down { ch in [`|`, `F`, `7`] }
		.left { ch in [`-`, `7`, `J`] }
		.up { ch in [`|`, `L`, `J`] }
	}
}

fn can_exit(ch rune, d Direction) bool {
	return ch == `.` || has_exit(ch, d)
}

struct DSU {
mut:
	parent []int
}

fn DSU.new(n int) DSU {
	return DSU{ parent: []int{len: n, init: index} }
}

fn (mut d DSU) find(x int) int {
	mut root := x
	for d.parent[root] != root {
		root = d.parent[root]
	}
	mut cur := x
	for d.parent[cur] != cur {
		next := d.parent[cur]
		d.parent[cur] = root
		cur = next
	}
	return root
}

fn (mut d DSU) union(a int, b int) {
	ra := d.find(a)
	rb := d.find(b)
	if ra != rb {
		d.parent[ra] = rb
	}
}

fn (mut d DSU) connected(a int, b int) bool {
	return d.find(a) == d.find(b)
}

fn complete_loop(grid [][]rune) [][]rune {
	mut g := grid.clone()
	h := g.len
	if h == 0 {
		return g
	}
	w := g[0].len
	if w == 0 {
		return g
	}

	mut dsu := DSU.new(h * w)

	for r in 0 .. h {
		for c in 0 .. w {
			ch := g[r][c]
			if ch == `.` || ch == `#` {
				continue
			}
			if has_exit(ch, .left) && c > 0 && g[r][c - 1] != `#` {
				dsu.union(r * w + c, r * w + c - 1)
			}
			if has_exit(ch, .right) && c + 1 < w && g[r][c + 1] != `#` {
				dsu.union(r * w + c, r * w + c + 1)
			}
			if has_exit(ch, .up) && r > 0 && g[r - 1][c] != `#` {
				dsu.union(r * w + c, (r - 1) * w + c)
			}
			if has_exit(ch, .down) && r + 1 < h && g[r + 1][c] != `#` {
				dsu.union(r * w + c, (r + 1) * w + c)
			}
		}
	}

	mut changed := true
	for changed {
		changed = false
		for r in 0 .. h {
			for c in 0 .. w {
				if g[r][c] != `.` {
					continue
				}

				lch := if c > 0 { g[r][c - 1] } else { `#` }
				rch := if c + 1 < w { g[r][c + 1] } else { `#` }
				uch := if r > 0 { g[r - 1][c] } else { `#` }
				dch := if r + 1 < h { g[r + 1][c] } else { `#` }

				// blocked
				mut lb := !can_exit(lch, .right)
				mut rb := !can_exit(rch, .left)
				mut ub := !can_exit(uch, .down)
				mut db := !can_exit(dch, .up)

				// connected
				lc := has_exit(lch, .right)
				rc := has_exit(rch, .left)
				uc := has_exit(uch, .down)
				dc := has_exit(dch, .up)

				// maybe connected
				lf := can_exit(lch, .right)
				rf := can_exit(rch, .left)
				uf := can_exit(uch, .down)
				df := can_exit(dch, .up)

				if !lb && !lc && c > 0 && g[r][c - 1] != `#` && dsu.connected(r * w + c, r * w + c - 1) {
					lb = true
				}
				if !rb && !rc && c + 1 < w && g[r][c + 1] != `#` && dsu.connected(r * w + c, r * w + c + 1) {
					rb = true
				}
				if !ub && !uc && r > 0 && g[r - 1][c] != `#` && dsu.connected(r * w + c, (r - 1) * w + c) {
					ub = true
				}
				if !db && !dc && r + 1 < h && g[r + 1][c] != `#` && dsu.connected(r * w + c, (r + 1) * w + c) {
					db = true
				}

				mut n := rune(0)
				if lb && rb {
					n = `|`
				}
				if ub && db {
					n = `-`
				}
				if lb && ub && rf && df {
					n = `F`
				}
				if rb && ub && lf && df {
					n = `7`
				}
				if lb && db && rf && uf {
					n = `L`
				}
				if rb && db && lf && uf {
					n = `J`
				}
				if lb && rb && uc && df {
					n = `|`
				}
				if lb && rb && uf && dc {
					n = `|`
				}
				if ub && db && lc && rf {
					n = `-`
				}
				if ub && db && lf && rc {
					n = `-`
				}
				if rc && dc {
					n = `F`
				}
				if lc && dc {
					n = `7`
				}
				if rc && uc {
					n = `L`
				}
				if lc && uc {
					n = `J`
				}
				if uc && dc {
					n = `|`
				}
				if lc && rc {
					n = `-`
				}

				if n != rune(0) {
					g[r][c] = n
					changed = true

					if has_exit(n, .left) && c > 0 && g[r][c - 1] != `#` {
						dsu.union(r * w + c, r * w + c - 1)
					}
					if has_exit(n, .right) && c + 1 < w && g[r][c + 1] != `#` {
						dsu.union(r * w + c, r * w + c + 1)
					}
					if has_exit(n, .up) && r > 0 && g[r - 1][c] != `#` {
						dsu.union(r * w + c, (r - 1) * w + c)
					}
					if has_exit(n, .down) && r + 1 < h && g[r + 1][c] != `#` {
						dsu.union(r * w + c, (r + 1) * w + c)
					}
				}
			}
		}
	}

	return g
}

grid := os.read_lines('input')!.map(|l| l.runes())
partial := repair(grid)
looped := complete_loop(partial)
print_grid(looped)
println(printing_time(partial))
println(printing_time(looped))
