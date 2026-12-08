# TesseraGrid for TempleOS

A native HolyC port of [TesseraGrid](https://github.com/HoneyBadgerUniverseLLC/TesseraGrid), a cellular automata laboratory.

Early development. All eleven rule engines are implemented; native TempleOS execution is not yet verified.

Copy both .HC files to one directory in TempleOS 5.03, change to that directory and include the application:

    #include "TesseraGrid.HC"

Use P to run or pause, N to step, M to change modes and Q to exit. See [controls](CONTROLS.md).

The grid is 72 by 48 cells. Native 16-color drawing; keyboard controls; no external runtime.

Developed by James Temple. A Honey Badger Universe LLC project, hosted on my personal GitHub. MIT license.
