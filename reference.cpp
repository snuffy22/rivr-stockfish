// Copyright (C) 2026 René Rebe <rene@exactco.de>
// SPDX-License-Identifier: GPL-3.0-or-later
// Uses Stockfish perft, Copyright (C) 2004-2026 The Stockfish developers.

#include <charconv>
#include <chrono>
#include <iostream>
#include <string_view>

#include "perft.h"

int main(int argc, char** argv) {
  using namespace Stockfish;
  using Clock = std::chrono::steady_clock;

  if (argc != 3 && !(argc == 4 && std::string_view(argv[3]) == "960")) {
    std::cerr << "usage: reference FEN DEPTH [960]\n";
    return 2;
  }
  std::string_view arg = argv[2];
  int depth;
  auto end = arg.data() + arg.size();
  auto result = std::from_chars(arg.data(), end, depth);
  if (result.ec != std::errc{} || result.ptr != end || depth < 1 || depth > MAX_PLY) {
    std::cerr << "invalid depth\n";
    return 2;
  }

  auto pos = std::make_unique<Position>();
  if (auto error = pos->set(argv[1], argc == 4)) {
    std::cerr << error->what() << '\n';
    return 2;
  }

  // The non-root specialization omits UCI output and expects at least two plies.
  auto start = Clock::now();
  auto nodes = depth == 1 ? MoveList<ALL>(*pos).size() : Benchmark::perft<false>(*pos, depth);
  auto elapsed = std::chrono::duration_cast<std::chrono::nanoseconds>(Clock::now() - start);
  std::cout << nodes << ' ' << elapsed.count() << '\n';
}
