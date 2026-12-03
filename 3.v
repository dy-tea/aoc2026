import os
import math

fn main() {
	lines := os.read_lines('input')!
	grid := lines.map(fn (s string) []rune {
		return s.runes()
	})
	grid_size := grid.len

	mut count := 0
	for i, row in grid {
		for j, ch in row {
			if ch == `#` {
				for size in 1 .. grid_size - math.max(i, j) {
					if grid[i][j + size] == `#` && grid[i + size][j] == `#` && grid[i + size][j + size] == `#` {
						count++
					}
				}
			}
		}
	}
	println(count)

	for i, row in grid {
		for j, ch in row {
			if ch == `#` {
				for p in 1 .. grid_size - i {
					for q in 1 .. grid_size - j {
						if i + p + q >= grid_size || j + q >= grid_size || j - p < 0 || j + q - p < 0 || j + q - p >= grid_size {
							continue
						}
						if grid[i + p][j + q] == `#` && grid[i + q][j - p] == `#` && grid[i + p + q][j + q - p] == `#` {
							count++
						}
					}
				}
			}
		}
	}
	println(count)
}
