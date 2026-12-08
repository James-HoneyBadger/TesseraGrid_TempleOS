# TesseraGrid for TempleOS

A native HolyC port of [TesseraGrid](https://github.com/HoneyBadgerUniverseLLC/TesseraGrid), a cellular automata laboratory.

![TesseraGrid running on TempleOS 5.03, December 8, 2026](docs/screenshot.png)

Eleven automata, custom rules, three boundary settings, a 72 by 48 grid, native 16-color graphics and keyboard editing.

Copy TGCore.HC and TesseraGrid.HC to the same directory in TempleOS 5.03. From a fresh visible terminal task, change to that directory and enter:

    #include "TesseraGrid.HC"

Use P to run or pause, N to step, M to change modes and Q to exit. See [controls](CONTROLS.md).

Compiled and tested natively in TempleOS 5.03 on December 8, 2026. The screenshot shows the running Conway simulation.

## Ownership and hosting

Developed by James Temple. This is a [Honey Badger Universe LLC](https://github.com/HoneyBadgerUniverseLLC) project hosted under the James-HoneyBadger personal GitHub account as an exception to the usual separation of LLC and personal repositories. Personal hosting does not change project ownership. The upstream TesseraGrid project remains in the LLC organization.

MIT license.
