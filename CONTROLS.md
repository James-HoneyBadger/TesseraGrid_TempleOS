# Controls

| Key | Action |
|---|---|
| P / N | Run or pause / step |
| M | Cycle automaton |
| G / R / C | Starter pattern / seeded random / clear |
| W A S D | Move cursor |
| Space / X | Paint / erase |
| F | Change brush state |
| E | Wrap, fixed, reflect (ant and hex always wrap) |
| + / - | Faster / slower |
| 0–8, B / V | Select neighbor count; toggle birth / survival for custom and Generations |
| K | Change Generations state count (3–15) |
| [ / ] | Change elementary rule (0–255) |
| Q / Escape | Exit |

The eleven automata are Conway, HighLife, Brian's Brain, Wireworld, Langton's Ant, custom B/S, Generations, hexagonal Life, Immigration, Rainbow and elementary 1D.

## Status

The engine runs in the portable C test harness. The TempleOS GUI and HolyC compilation require guest qualification. Hexagonal Life currently uses a rectangular display; native hex drawing, mouse editing, RLE, history, sessions and advanced analysis are planned.

The rule logic follows the existing Windows 2000 port, not a claim of exact parity with the Rust desktop engine.

## Host tests

    cc -std=c99 -O2 -Wall -Wextra -Werror tests/core.c -o /tmp/tg-core
    /tmp/tg-core

For a native test, include the app in a fresh TempleOS task, confirm drawing, try all modes and controls, and quit back to the prompt. Do not treat host tests as proof of HolyC compiler compatibility.
