use std::env;
use std::fs;

const PATTERN: &str = "roygbv";

fn load_file(path: &String) -> String {
    fs::read_to_string(path)
        .expect("Error reading file")
        .trim()
        .to_string()
}

fn part1(input: &str) -> usize {
    let mut stream = PATTERN.chars().cycle();
    stream.next();

    input
        .chars()
        .map(|target| {
            stream
                .position(|c| c == target)
                .expect("Char not in pattern")
                + 1
        })
        .sum()
}

fn part2(input: &str) -> usize {
    let mut optimal = String::with_capacity(input.len());

    let optimal_order = PATTERN
        .chars()
        .take(1)
        .chain(PATTERN.chars().rev().take(PATTERN.len() - 1));

    for target in optimal_order {
        let count = input.chars().filter(|&c| c == target).count();
        optimal.extend(std::iter::repeat(target).take(count));
    }

    part1(&optimal)
}

fn main() {
    let args: Vec<String> = env::args().collect();
    if args.len() < 2 {
        panic!("No file provided");
    }

    let input = load_file(&args[1]);
    println!("Part 1 solution is {}", part1(&input));
    println!("Part 2 solution is {}", part2(&input));
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn part1_test() {
        assert_eq!(part1(&"obbvb"), 16);
        assert_eq!(part1(&"roygbv"), 11);
        assert_eq!(part1(&"vbgyor"), 30);
        assert_eq!(part1(&"vvvvvv"), 35);
    }

    #[test]
    fn part2_test() {
        assert_eq!(part2(&"rybryb"), 32);
        assert_eq!(part2(&"vrvbvg"), 33);
        assert_eq!(part2(&"groovyyoyo"), 55);
        assert_eq!(part2(&"roygbvroygbvroygbv"), 103);
    }
}
