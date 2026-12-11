package main

import "core:fmt"
import "core:testing"

main :: proc() {
  fmt.println("Part 1:", part1())
  // fmt.println("Part 2:", part2())
}

@(private)
DAY3_DATA :: #load("day3.dat", string)

@(private)
part1 :: proc(forest := DAY3_DATA) -> uint {
  return 0
}

@(test)
test_part1 :: proc(t: ^testing.T) {

}
