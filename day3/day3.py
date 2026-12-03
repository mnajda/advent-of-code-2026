import sys
from itertools import combinations, permutations


def find_trees(input):
    return [
        (row, col)
        for row, line in enumerate(input.splitlines())
        for col, char in enumerate(line)
        if char == "#"
    ]


def part1(input):
    trees = find_trees(input)

    return sum(
        x2 != x1
        and x2 - x1 == y2 - y1
        and (x1, y2) in trees
        and (x2, y1) in trees
        for (x1, y1), (x2, y2) in combinations(trees, 2)
    )


def part2(input):
    trees = find_trees(input)

    points = {complex(x, y) for x, y in trees}
    return sum(
        (b + (b - a) * 1j) in points and (a + (b - a) * 1j) in points
        for a, b in permutations(points, 2)
    ) // 4


if __name__ == "__main__":
    path = sys.argv[1]
    with open(path, "r") as file:
        input = file.read()

        print(f"Part 1 solution is {part1(input)}")
        print(f"Part 2 solution is {part2(input)}")
