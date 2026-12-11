import os

struct Event {
mut:
	pos   i64
	delta i64
}

struct Instruction {
	sub  bool
	x    i64
	cond u8
	y    i64
}

fn Instruction.new(s string) Instruction {
	line := s[6..]
	parts := line.split(' ')
	has_cond := parts.len > 3
	cond := if has_cond { parts[5][0] } else { u8(0) }
	y := if has_cond { parts[6].i64() } else { i64(0) }
	sub, x := if parts[0] == 'acc' { false, parts[2].i64() } else { true, parts[0].i64() }
	return Instruction{ sub: sub, x: x, cond: cond, y: y }
}

@[direct_array_access]
fn prefix_sum(events []Event, threshold i64) i64 {
	mut sum := i64(0)
	for e in events {
		if e.pos <= threshold {
			sum += e.delta
		}
	}
	return sum
}

lines := os.read_lines('input')!
inf := i64(1) << 62

mut acc := i64(2026)
mut events := [Event{ pos: -inf, delta: 1 }, Event{ pos: inf, delta: -1 }]
for line in lines {
	ins := Instruction.new(line)

	if ins.cond == 0 || (ins.cond == u8(`<`) && acc < ins.y) || (ins.cond == u8(`>`) && acc > ins.y) {
		acc = if ins.sub { ins.x - acc } else { acc + ins.x }
	}

	mut next := []Event{cap: events.len + 2}
	if ins.sub {
		if ins.cond == 0 {
			for e in events {
				next << Event{ pos: ins.x + 1 - e.pos, delta: -e.delta }
			}
		} else if ins.cond == u8(`<`) {
			s := prefix_sum(events, ins.y - 1)
			for e in events {
				next << if e.pos < ins.y {
					Event{ pos: ins.x + 1 - e.pos, delta: -e.delta }
				} else {
					Event{ pos: e.pos, delta: e.delta }
				}
			}
			next << [Event{ pos: ins.y, delta: s }, Event{ pos: ins.x - ins.y + 1, delta: s }]
		} else {
			s := prefix_sum(events, ins.y)
			for e in events {
				next << if e.pos > ins.y {
					Event{ pos: ins.x + 1 - e.pos, delta: -e.delta }
				} else {
					Event{ pos: e.pos, delta: e.delta }
				}
			}
			next << [Event{ pos: ins.y + 1, delta: -s }, Event{ pos: ins.x - ins.y, delta: -s }]
		}
	} else {
		if ins.cond == 0 {
			for e in events {
				next << Event{ pos: e.pos + ins.x, delta: e.delta }
			}
		} else if ins.cond == u8(`<`) {
			s := prefix_sum(events, ins.y - 1)
			for e in events {
				next << Event{ pos: if e.pos < ins.y { e.pos + ins.x } else { e.pos }, delta: e.delta }
			}
			next << [Event{ pos: ins.y, delta: s }, Event{ pos: ins.y + ins.x, delta: -s }]
		} else {
			s := prefix_sum(events, ins.y)
			for e in events {
				next << Event{ pos: if e.pos > ins.y { e.pos + ins.x } else { e.pos }, delta: e.delta }
			}
			next << [Event{ pos: ins.y + 1, delta: -s }, Event{ pos: ins.y + 1 + ins.x, delta: s }]
		}
	}
	unsafe {
		events = next
	}
}

println(acc)
println(prefix_sum(events, 2026))
