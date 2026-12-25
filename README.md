# ⏱️ Digital Stopwatch in 8086 Assembly

A keyboard-controlled digital stopwatch written in 8086 Assembly Language for EMU8086, built as a project for the Computer Organization and Assembly Language (COAL) course.

## Features

- Displays elapsed time as `HH:MM:SS`
- Pause, resume, reset and stop from the keyboard
- Accepts both uppercase and lowercase keys
- Shows the current status on screen

## Controls

| Key | Action |
|-----|--------|
| `P` | Pause |
| `R` | Resume |
| `C` | Reset to `00:00:00` |
| `Q` | Stop, then press any key to exit |

## How to Run

1. Install EMU8086.
2. Open `DIGITAL_STOPWATCH.ASM`.
3. Click **emulate**, then **run**.
4. Click the emulator screen and use the keys above.

## How It Works

The program switches to video mode `13h`, then loops continuously. It reads the system time and advances the stopwatch when the second changes, and checks the keyboard without stopping the timer.

| Interrupt | Purpose |
|-----------|---------|
| `INT 10h` | Video mode, cursor position and text output |
| `INT 16h` | Keyboard input |
| `INT 21h, AH=2Ch` | Read system time |
| `INT 21h, AH=4Ch` | Exit the program |

## Limitations

- Resolution is one second, and a partial second is lost on pause and resume.
- Text appears grey in our EMU8086 test run, despite the color values in the code.

## Team

| Member | Contribution |
|--------|--------------|
| Zoha Tariq | User interface and display |
| Huma Zafar | Timing logic |
| M Wajeh Ul Hassan | Keyboard control and program flow |
| Eman Nazeer | Time display and number conversion |

**Instructor:** Sir Hasnain Khan
