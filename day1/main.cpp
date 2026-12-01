#include <iostream>
#include <vector>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <unordered_map>
#include <algorithm>
#include <ranges>

using Inputs = std::vector<std::int16_t>;
using Frequency = std::pair<std::int16_t, std::size_t>;

std::int16_t ParseToNumber(std::string input)
{
    std::int16_t number{};
    std::ignore = std::from_chars(input.data(), input.data() + input.size(), number);
    return number;
}

Inputs LoadFile(const std::filesystem::path& filepath)
{
    auto inputs = Inputs{};

    auto file = std::ifstream{filepath};
    auto input = std::string{};
    while (std::getline(file, input))
    {
        inputs.push_back(ParseToNumber(std::move(input)));
    }

    return inputs;
}

std::vector<Frequency> CountFrequencies(const Inputs& inputs)
{
    auto counts = std::unordered_map<std::int16_t, std::size_t>{};

    for (const auto& input : inputs)
    {
        ++counts[input];
    }

    return counts | std::ranges::to<std::vector<Frequency>>();
}

std::size_t Multiply(const std::vector<Frequency>& frequencies)
{
    auto top_three = frequencies | std::views::take(3) | std::views::keys;
    return std::ranges::fold_left(top_three, 1, std::multiplies<>{});
}

void Part1(const Inputs& inputs)
{
    auto frequencies = CountFrequencies(inputs);
    std::ranges::sort(frequencies, std::ranges::greater{}, [](const auto& pair) { return pair.second; });

    const auto result = Multiply(frequencies);

    std::cout << "Part 1 solution is " << result << '\n';
}

void Part2(const Inputs& inputs)
{
    auto frequencies = CountFrequencies(inputs);
    std::ranges::sort(frequencies, std::ranges::less{}, [](const auto& pair) { return pair.second; });

    const auto result = Multiply(frequencies);

    std::cout << "Part 1 solution is " << result << '\n';
}

int main(int argc, char** argv)
{
    if (argc < 2)
    {
        throw std::runtime_error("Provide filepath");
    }

    const auto input = LoadFile(argv[1]);

    Part1(input);
    Part2(input);
}
