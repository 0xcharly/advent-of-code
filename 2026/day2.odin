package main

import "core:fmt"
import "core:testing"

main :: proc() {
	fmt.println("Part 1:", part1())
	fmt.println("Part 2:", part2())
}

@(private)
DAY2_DATA :: #load("day2.dat", string)
@(private)
WAYPOINTS :: "roygbv"

@(private)
part1 :: proc(program := DAY2_DATA) -> uint {
	result := 0
	for inst in transmute([]u8)program {
		from := result % len(WAYPOINTS)
		if to := index_of_inst(inst); to >= 0 do result += distance(from, to)
	}
	return uint(result)
}

// Always picking the farthest remaining waypoint produces a fixed color order:
//   1. Once at a color, repeating that same color is always the max distance (6),
//      so all instructions of the current color are exhausted in one contiguous block.
//   2. Once exhausted, the next farthest color is the first remaining one going
//      backward around the cycle `roygbv` (distance 5, then 4, ..., down to 1).
//
// Starting at red (0), the rearranged program is therefore always a subsequence
// of `r, v, b, g, y, o` (indices 0, 5, 4, 3, 2, 1) with each present color grouped
// together. We only need to count occurrences of each color in one pass, then
// sum the transition into each present group plus `(count - 1) * 6` within it.
@(private)
part2 :: proc(program := DAY2_DATA) -> uint {
	counts: [len(WAYPOINTS)]int

	for inst in transmute([]u8)program {
		if inst_idx := index_of_inst(inst); inst_idx >= 0 do counts[inst_idx] += 1
	}

	result := 0
	cursor := 0 // Starts at red (0)
	for inst_idx in ([?]int{0, 5, 4, 3, 2, 1}) {
		if counts[inst_idx] == 0 do continue
		result += distance(cursor, inst_idx) + (counts[inst_idx] - 1) * len(WAYPOINTS)
		cursor = inst_idx
	}

	return uint(result)
}

@(private)
index_of_inst :: proc(inst: u8) -> int {
	switch inst {
	case 'r':
		return 0
	case 'o':
		return 1
	case 'y':
		return 2
	case 'g':
		return 3
	case 'b':
		return 4
	case 'v':
		return 5
	case:
		return -1
	}
}

@(private)
distance :: proc(from, to: int) -> int {
	return to - from if to > from else to + len(WAYPOINTS) - from
}

@(test)
test_day2 :: proc(t: ^testing.T) {
	testing.expect_value(t, part1(program = "roygbv"), 11)
	testing.expect_value(t, part1(program = "vbgyor"), 30)
	testing.expect_value(t, part1(program = "vvvvvv"), 35)

	testing.expect_value(t, part2(program = "vrvbvg"), 33) // rvvvbg
	testing.expect_value(t, part2(program = "groovyyoyo"), 55)
	testing.expect_value(t, part2(program = "roygbvroygbvroygbv"), 103)
}
