# Stockfish perft in rivr

A standalone port of the scalar legal move generator and perft traversal from
[Stockfish 84eda064](https://github.com/official-stockfish/Stockfish/tree/84eda064146c63fa3b75464ad423d6bffce4d659).
The CLI takes a quoted FEN, a positive depth and an optional `960` flag.
It prints the leaf count and elapsed nanoseconds. It accepts ordinary and
file-letter castling rights. The flag affects upstream UCI move spelling,
which this count-only driver omits.

The port retains the captures/quiet moves/evasions split, pin and threat
masks, hyperbola quintessence slider attacks, make/undo, Zobrist and material
updates, dirty threat lists and repetition checks. As in perft.h, depth two
counts legal replies directly. Fixed-depth perft needs only the active state
stack, so the port uses contiguous history through Stockfish's MAX_PLY.
The C++ template parameters for move generation become rivr arguments.
The driver handles valid benchmark FENs and uses a simpler parser and
diagnostics than the engine. There is no search or neural evaluation.

## Reproduce on Linux x86-64

Use rivr fc994a6f with its standard library and a checkout of Stockfish.
Run from this directory. The reference links the original source directly
and calls Benchmark::perft<false> to omit UCI root printing. Both drivers
time only traversal, excluding initialization, FEN parsing and output.

```sh
ulimit -d 2097152
mkdir -p tmp objs
git clone https://github.com/official-stockfish/Stockfish.git tmp/sf
git -C tmp/sf checkout --detach 84eda064146c63fa3b75464ad423d6bffce4d659
timeout 180 ./build-reference.sh tmp/sf/src objs/reference
timeout 60 rivr -O2 --cpu generic main.rv -o objs/perft
./check.sh tmp/sf/tests/perft.sh objs/reference objs/perft
MAX_DEPTH=7 ./check.sh tmp/sf/tests/perft.sh objs/reference objs/perft
PIN=4 ./bench.sh objs/reference objs/perft
```

The default check caps all 20 upstream cases at depth four. At full depth
the script also compares each binary to the published count. For 32-bit
big-endian PowerPC use `rivr -O2 --target ppc main.rv -o objs/ppc`
and pass `objs/ppc qemu-ppc` as the last two arguments after the reference
executable in the default check.

## Baseline

One timed run per position on logical CPU 4 of an AMD Ryzen 9 7950X.
G++ 14.2.0 used -O2 -march=x86-64 with Stockfish's scalar SSE2 baseline.
rivr used -O2 --cpu generic (x86-64, SSE2). The node counts agreed.

| Position | Depth | Nodes | Stockfish ns | rivr ns |
|---|---:|---:|---:|---:|
| Start | 6 | 119060324 | 553514957 | 767698385 |
| Kiwipete | 5 | 193690690 | 649220558 | 784196843 |
| Endgame | 7 | 178633661 | 1015226569 | 1288592704 |
| Chess960 | 5 | 79014522 | 290633287 | 344464395 |

Summing nodes and elapsed time gives 227.4 million nodes/s for Stockfish
and 179.1 million for rivr (78.8%). This compares the two implementations
including their language and data representation differences.

Distributed under GPL-3.0-or-later. See COPYING and AUTHORS from Stockfish.
