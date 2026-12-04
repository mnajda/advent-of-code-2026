import os
import std/[sets, strutils, sequtils, math]

const Wildcard = '?'

proc pickCharacters(barcode: string, offset: int, step: int): seq[char] =
  countup(offset, barcode.high, step).toSeq().mapIt(barcode[it])

proc isSingleColor(colors: seq[char]): bool =
  (colors.toHashSet() - [Wildcard].toHashSet()).len <= 1

proc canPrintWith(barcode: string, length: int): bool =
  (0 ..< length).allIt(barcode.pickCharacters(it, length).isSingleColor())

proc shortestPatternLength(barcode: string): int =
  for length in 1 .. barcode.len:
    if barcode.canPrintWith(length):
      return length

proc part1(input: seq[string]): int =
  input.map(shortestPatternLength).sum()

proc part2(input: seq[string]): int =
  input.join().shortestPatternLength()

let filepath = paramStr(1)
let input = readFile(filepath).splitWhitespace()

echo "Part 1 solution is ", part1(input)
echo "Part 2 solution is ", part2(input)
