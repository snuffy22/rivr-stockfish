#!/bin/bash
# Copyright (C) 2026 René Rebe <rene@exactco.de>
# SPDX-License-Identifier: GPL-3.0-or-later
set -eu
ulimit -d "${RIVR_MEMLIMIT:-2097152}"
reference=${1:?reference binary required}
port=${2:?rivr perft binary required}

run() {
    local name=$1 expected=$2 original result nodes ns ref_nodes ref_ns
    shift 2
    original=$(timeout 180 taskset -c "${PIN:-0}" "$reference" "$@")
    result=$(timeout 180 taskset -c "${PIN:-0}" "$port" "$@")
    read -r ref_nodes ref_ns <<< "$original"
    read -r nodes ns <<< "$result"
    if [[ $nodes != "$expected" || $ref_nodes != "$expected" ]]; then
        echo "$name expected $expected, got Stockfish $ref_nodes and rivr $nodes" >&2
        exit 1
    fi
    printf '%s %s %s %s\n' "$name" "$nodes" "$ref_ns" "$ns"
}

echo "position nodes stockfish_ns rivr_ns"
run start-d6 119060324 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1' 6
run kiwipete-d5 193690690 'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1' 5
run endgame-d7 178633661 '8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1' 7
run chess960-d5 79014522 'rr6/2kpp3/1ppnb1p1/p4q1p/P4P1P/1PNN2P1/2PP2Q1/1K2RR2 w E - 1 19' 5 960
