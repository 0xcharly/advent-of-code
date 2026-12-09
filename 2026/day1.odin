package main

import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:testing"

main :: proc() {
	if part1, part2, ok := day1(); ok {
		fmt.println("Part 1:", part1)
		fmt.println("Part 2:", part2)
	}
}

@(private)
Entry :: struct {
	id:    uint,
	count: uint,
}

@(private)
DAY1_DATA :: #load("day1.dat", string)

@(private)
day1 :: proc(data := DAY1_DATA) -> (part1, part2: uint, ok: bool) {
	id_counts := make(map[uint]uint)
	defer delete(id_counts)

	it := data
	for line in strings.split_lines_iterator(&it) {
		id, ok := strconv.parse_uint(line)
		if !ok {
			fmt.eprintfln("Invalid ID (expected unsigned int, got %q)", line)
			return 0, 0, false
		}
		id_counts[id] += 1
	}

	top := [3]Entry{}
	bottom := [3]Entry{{0, max(uint)}, {0, max(uint)}, {0, max(uint)}}
	for id, count in id_counts {
		if count > top[2].count {
			top[2] = {id, count}
			if top[2].count > top[1].count do top[1], top[2] = top[2], top[1]
			if top[1].count > top[0].count do top[0], top[1] = top[1], top[0]
		}

		if count < bottom[2].count {
			bottom[2] = {id, count}
			if bottom[2].count < bottom[1].count do bottom[1], bottom[2] = bottom[2], bottom[1]
			if bottom[1].count < bottom[0].count do bottom[0], bottom[1] = bottom[1], bottom[0]
		}
	}

	return product(top[:]), product(bottom[:]), true
}

@(private)
product :: proc(arr: []Entry) -> uint {
	return slice.reduce(arr, uint(1), proc(acc: uint, elem: Entry) -> uint {
		return acc * elem.id
	})
}

@(test)
test_day1 :: proc(t: ^testing.T) {
	sample :: `57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
`

	part1, part2, ok := day1(sample)
	testing.expect(t, ok, "day1 should succeed on valid input")
	testing.expect_value(t, part1, uint(186276))
	testing.expect_value(t, part2, uint(193050))
}
