#!/bin/bash
# Copyright (C) 2026 René Rebe <rene@exactco.de>
# SPDX-License-Identifier: GPL-3.0-or-later
set -eu
ulimit -d "${RIVR_MEMLIMIT:-2097152}"
tests=${1:?Stockfish tests/perft.sh required}
reference=${2:?reference binary required}
rivr=${3:?rivr perft binary required}
runner=()
if [[ -n ${4:-} ]]; then
    runner=("$4")
fi

nodes() {
    local result
    result=$(timeout "${RIVR_TIMEOUT:-60}" "$@") || return 1
    if [[ ! $result =~ ^([0-9]+)[[:space:]]+[0-9]+$ ]]; then
        echo "Invalid perft output from $1: $result" >&2
        return 1
    fi
    echo "${BASH_REMATCH[1]}"
}

# Read Stockfish's data without running its expect harness.
pattern='^run_test "([^"]+)" ([0-9]+) ([0-9]+) "(true|false)"$'
limit=${MAX_DEPTH:-4}
[[ $limit =~ ^[1-9][0-9]*$ ]] || exit 2
count=0
while IFS= read -r line; do
    [[ $line == 'run_test '* ]] || continue
    if [[ ! $line =~ $pattern ]]; then
        echo "Unexpected test format: $line" >&2
        exit 1
    fi
    fen=${BASH_REMATCH[1]#fen }
    depth=${BASH_REMATCH[2]}
    expected=${BASH_REMATCH[3]}
    chess960=${BASH_REMATCH[4]}
    if [[ $fen == startpos ]]; then
        fen='rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1'
    elif [[ $fen =~ ^[^[:space:]]+\ [wb]\ [^[:space:]]+\ [^[:space:]]+$ ]]; then
        fen+=' 0 1'
    fi
    args=("$fen" "$((depth < limit ? depth : limit))")
    if [[ $chess960 == true ]]; then
        args+=(960)
    fi
    original=$(nodes "$reference" "${args[@]}")
    port=$(nodes "${runner[@]}" "$rivr" "${args[@]}")
    if (( depth > limit )); then
        expected=$original
    fi
    if [[ $original != "$expected" || $port != "$expected" ]]; then
        echo "Failed ${args[*]}: Stockfish $original, rivr $port, expected $expected" >&2
        exit 1
    fi
    count=$((count + 1))
done < "$tests"
if (( count == 0 )); then
    echo "No perft tests found in $tests" >&2
    exit 1
fi
echo "$count Stockfish perft cases passed with depth limit $limit"
