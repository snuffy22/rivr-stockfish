#!/bin/sh
# Copyright (C) 2026 René Rebe <rene@exactco.de>
# SPDX-License-Identifier: GPL-3.0-or-later
set -eu
src=${1:?Stockfish src directory required}
out=${2:?output file required}

# Drop unreachable engine functions so the benchmark needs no neural network.
g++ -std=c++17 -O2 -march=x86-64 -DNDEBUG -DIS_64BIT -DUSE_SSE2 -fno-exceptions \
    -ffunction-sections -fdata-sections -Wl,--gc-sections -I"$src" \
    reference.cpp "$src/attacks.cpp" "$src/bitboard.cpp" "$src/movegen.cpp" \
    "$src/position.cpp" -o "$out"
