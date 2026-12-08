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

The engine passed the portable C harness and the native HolyC qualification script on TempleOS 5.03. Conway Life was observed running in the graphical interface. Hexagonal Life currently uses a rectangular display; native hex drawing, mouse editing, RLE, history, sessions and advanced analysis are planned.

The rule logic follows the existing Windows 2000 port, not a claim of exact parity with the Rust desktop engine.

## Host tests

    cc -std=c99 -O2 -Wall -Wextra -Werror tests/core.c -o /tmp/tg-core
    /tmp/tg-core

## Native tests

Copy tests/native.HC alongside TGCore.HC. In a fresh TempleOS terminal task, change to that directory and include native.HC. The test returns zero on success, otherwise a nonzero fixture number.

On December 8, 2026, the native compiler accepted the application and the test job returned zero. The screenshot confirms native Conway Life execution. Full interactive testing of all controls and graphical modes remains outstanding.

When launching from a raw spawned task rather than a visible terminal, the caller must make that task visible, enable focus and update the window Z buffer. The first remote launch used HB Guest Agent with a separate HolyC command to reveal the task.
