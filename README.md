# TYPE PRO - COAL EDITION
A 16-bit DOS Assembly typing tutor built with TASM/TLINK.

## Features
- **3 Difficulty Levels**: Easy sentences, Medium complex text, Hard randomized strings
- **Performance Metrics**: Accuracy %, Time Taken, Words Per Minute (WPM)
- **Retry Loop**: Practice multiple rounds without restarting

## Build & Run (DOSBox)
```bash
mount c /path/to/typing
c:
tasm test.asm
tlink test.obj
test.exe
```

## Files
- `test.asm` — Main source code
- `TASM.EXE` — Borland Turbo Assembler 5.0
- `TLINK.EXE` — Borland Turbo Linker 5.0
