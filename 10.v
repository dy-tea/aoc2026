import os
import math
import arrays
import datatypes

const moves = [[-1, 0], [0, -1], [1, 0], [0, 1]]

@[direct_array_access]
fn split_into_grids(lines []string) [][][]rune {
	mut grids := [][][]rune{}
	mut curr_grid := [][]rune{}
	for line in lines {
		if line.len == 0 {
			grids << curr_grid.clone()
			curr_grid.clear()
		} else {
			curr_grid << line.runes()
		}
	}
	if curr_grid.len > 0 {
		grids << curr_grid
	}
	return grids
}

@[direct_array_access]
fn split_grid_into_subgrids(grid [][]rune) [][][]bool {
	mut subgrids := [][][]bool{}
	robot_count := arrays.fold(grid[1], 0, |acc, elm| acc + if elm == `@` { 1 } else { 0 })
	subgrid_width := (grid[0].len - robot_count - 1) / robot_count
	for j in 0 .. robot_count {
		mut subgrid := [][]bool{}
		for line in grid[1..grid.len - 1] {
			start := j * subgrid_width + j + 1
			mut new_line := []bool{}
			for ch in line[start..start + subgrid_width] {
				new_line << ch != `#`
			}
			subgrid << new_line
		}
		subgrids << subgrid
	}
	return subgrids
}

fn parse(lines []string) [][][][]bool {
	return split_into_grids(lines).map(|g| split_grid_into_subgrids(g))
}

@[direct_array_access]
fn shortest_path(grid [][]bool, visited map[string]bool, x int, y int, cost int) int {
	if x == grid.len - 1 && y == grid[0].len - 1 {
		return cost
	}

	mut v := visited.clone()
	v['${x},${y}'] = true

	mut shortest := math.maxof[int]()
	for dir in moves {
		dx, dy := dir[0], dir[1]
		nx, ny := x + dx, y + dy
		if nx == -1 || ny == -1 || nx == grid.len || ny == grid[0].len || !grid[nx][ny] || '${nx},${ny}' in visited {
			continue
		}
		s := shortest_path(grid, v, nx, ny, cost + 1)
		if s < shortest {
			shortest = s
		}
	}

	return shortest
}

struct State {
	pos []int
	key string
	g   int
	f   int
}

fn (a State) < (b State) bool {
	return a.f < b.f
}

@[direct_array_access]
fn distance(grid [][]bool) [][]int {
	h, w := grid.len, grid[0].len
	mut dist := [][]int{len: h, init: []int{len: w, init: -1}}
	mut queue := []int{cap: h * w}
	dist[h - 1][w - 1] = 0
	queue << (h - 1) * w + (w - 1)
	mut head := 0
	for head < queue.len {
		p := queue[head]
		head++
		x, y := p / w, p % w
		for d in moves {
			nx, ny := x + d[0], y + d[1]
			if nx >= 0 && nx < h && ny >= 0 && ny < w && grid[nx][ny] && dist[nx][ny] == -1 {
				dist[nx][ny] = dist[x][y] + 1
				queue << nx * w + ny
			}
		}
	}
	return dist
}

@[direct_array_access]
fn heuristic(pos []int, grids [][][]bool, dists [][][]int) int {
	mut best := 0
	for i, p in pos {
		w := grids[i][0].len
		d := dists[i][p / w][p % w]
		if d < 0 {
			return math.maxof[int]()
		}
		if d > best {
			best = d
		}
	}
	return best
}

@[direct_array_access]
fn broadcast(grids [][][]bool, pos []int, dir []int) []int {
	mut next := pos.clone()
	for i, p in pos {
		g := grids[i]
		h, w := g.len, g[0].len
		x, y := p / w, p % w
		nx, ny := x + dir[0], y + dir[1]
		if nx >= 0 && nx < h && ny >= 0 && ny < w && g[nx][ny] {
			next[i] = nx * w + ny
		}
	}
	return next
}

@[direct_array_access]
fn solve_broadcast(group [][][]bool) !int {
	mut dists := [][][]int{cap: group.len}
	mut targets := []int{cap: group.len}
	mut start := []int{len: group.len, init: 0}
	for grid in group {
		dists << distance(grid)
		targets << (grid.len - 1) * grid[0].len + (grid[0].len - 1)
	}

	mut heap := datatypes.MinHeap[State]{}
	start_key := start.str()
	heap.insert(State{
		pos: start
		key: start_key
		g:   0
		f:   heuristic(start, group, dists)
	})
	mut best := map[string]int{}
	best[start_key] = 0

	for heap.len() > 0 {
		s := heap.pop() or { break }
		if s.g > best[s.key] {
			continue
		}
		if s.pos == targets {
			return s.g
		}
		for dir in moves {
			np := broadcast(group, s.pos, dir)
			if np == s.pos {
				continue
			}
			ng := s.g + 1
			key := np.str()
			if key in best && best[key] <= ng {
				continue
			}
			best[key] = ng
			heap.insert(State{
				pos: np
				key: key
				g:   ng
				f:   ng + heuristic(np, group, dists)
			})
		}
	}

	return error('no solution')
}

lines := os.read_lines('input')!
subgrids := parse(lines)

mut product := 1
for group in subgrids {
	mut sum := 0
	for grid in group {
		sum += shortest_path(grid, {}, 0, 0, 0)
	}
	product *= sum
}
println(product)

product = 1
for group in subgrids {
	product *= solve_broadcast(group)!
}
println(product)
