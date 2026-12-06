import os
import maps
import math

fn min_path(rels map[int][]int, start int, end int) []int {
	if start == end {
		return [start]
	}

	mut seen := map[int]bool{}
	mut prev := map[int]int{}
	mut queue := [start]
	seen[start] = true
	mut found := false

	for head := 0; head < queue.len; head++ {
		cur := queue[head]
		if cur == end {
			found = true
			break
		}

		for next in rels[cur] {
			if seen[next] {
				continue
			}
			seen[next] = true
			prev[next] = cur
			queue << next
		}
	}

	if !found {
		return []
	}

	mut path := []int{}
	mut cur := end
	for {
		path << cur
		if cur == start {
			break
		}
		cur = prev[cur]
	}
	return path.reverse()
}

fn distances(rels map[int][]int, start int) map[int]int {
	mut dist := {
		start: 0
	}
	mut queue := [start]

	for head := 0; head < queue.len; head++ {
		cur := queue[head]
		for next in rels[cur] {
			if next in dist {
				continue
			}
			dist[next] = dist[cur] + 1
			queue << next
		}
	}

	return dist
}

fn populate_grid(rels map[int][]int) [][]int {
	corners := maps.filter(rels, |k, v| v.len == 2).keys()
	a := corners[0]

	mut grid_size := 0
	for c in corners[1..] {
		p := min_path(rels, a, c)
		if grid_size == 0 || p.len < grid_size {
			grid_size = p.len
		}
	}

	mut b := a
	for c in corners[1..] {
		p := min_path(rels, a, c)
		if p.len == grid_size {
			b = c
			break
		}
	}

	da := distances(rels, a)
	db := distances(rels, b)
	n := grid_size

	mut grid := [][]int{len: n, init: []int{len: n}}
	for node, d_a in da {
		d_b := db[node]
		r := (d_a + d_b - (n - 1)) / 2
		c := (d_a - d_b + (n - 1)) / 2
		grid[r][c] = node
	}

	return grid
}

struct Point {
	x int
	y int
}

fn find_point(grid [][]int, val int) Point {
	for i in 0 .. grid.len {
		for j in 0 .. grid.len {
			if grid[i][j] == val {
				return Point{ x: i, y: j }
			}
		}
	}
	return Point{ x: 0, y: 0 }
}

fn fit(a [3]Point, b [3]Point) (f64, f64, f64) {
	size := 3
	mut ax := f64(0)
	mut ay := f64(0)
	mut bx := f64(0)
	mut by := f64(0)
	for i in 0 .. size {
		ax += a[i].x
		ay += a[i].y
		bx += b[i].x
		by += b[i].y
	}
	ax /= size
	ay /= size
	bx /= size
	by /= size

	mut dot := f64(0)
	mut cross := f64(0)
	for i in 0 .. size {
		x := f64(a[i].x) - ax
		y := f64(a[i].y) - ay
		u := f64(b[i].x) - bx
		v := f64(b[i].y) - by
		dot += x * u + y * v
		cross += x * v - y * u
	}

	angle := math.atan2(cross, dot)
	c := math.cos(angle)
	s := math.sin(angle)
	tx := bx - (c * ax - s * ay)
	ty := by - (s * ax + c * ay)
	return angle, tx, ty
}

fn (p Point) transform(angle f64, tx f64, ty f64) Point {
	c := math.cos(angle)
	s := math.sin(angle)
	return Point{
		x: int(c * p.x - s * p.y + tx)
		y: int(s * p.x + c * p.y + ty)
	}
}

lines := os.read_lines('input')!
mut rels := map[int][]int{}
for line in lines {
	left, right := line.split_once('-') or { return }
	rels[left.int()] = right.split(',').map(|e| e.int())
}
for k, vals in rels {
	for v in vals {
		if v !in rels {
			rels[v] = [k]
		}
		if k !in rels[v] {
			rels[v] << k
		}
	}
}

grid := populate_grid(rels)
println(grid[grid.len / 2][grid.len / 2])

p1 := find_point(grid, 1)
p2 := find_point(grid, 2)
p3 := find_point(grid, 3)
p2026 := find_point(grid, 2026)
angle, tx, ty := fit([p1, p2, p3], [Point{47, 30}, Point{29, 59}, Point{56, 35}])
result := p2026.transform(angle, tx, ty)
println('${result.x},${result.y}')
