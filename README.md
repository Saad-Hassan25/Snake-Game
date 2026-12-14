# Snake for DOS

![Snake title screen with orange text and an orange border on a black background](project-cover.svg)

I built this Snake game for my Computer Organization and Assembly Language (COAL) course. It runs in DOS text mode and is written in 16-bit x86 assembly.

## Build and run

You need [DOSBox](https://www.dosbox.com/) and a **DOS build of [NASM](https://www.nasm.us/)**. The commands below run the assembler inside DOSBox.

1. Download or clone this repository. This example uses `S:\Snake-Game` for the folder containing `Game.asm` and `S:\NASM` for the folder containing `nasm.exe`.
2. Open DOSBox. On the original setup, launch `S:\NASM\DOSBox-0.74-3\DOSBox.exe`.
3. Enter these commands at the DOSBox prompt. Change the two Windows paths if your folders are elsewhere.

```dos
mount c "S:\Snake-Game"
mount d "S:\NASM"
c:
d:\nasm.exe -f bin Game.asm -o GAME.COM
GAME.COM
```

NASM creates `GAME.COM` in the project folder. After editing `Game.asm`, run the last two commands again. To replay without rebuilding, type `GAME.COM` from the same DOSBox prompt.

## How to play

Press **Space** to start. The snake moves right. Guide the `+` head to the orange diamond and avoid the walls and your own tail. Each diamond adds one point and one `*` segment. The snake speeds up every five points until it reaches its speed limit.

| Key | Action |
| --- | --- |
| 1, 2, 3 | Select Slow, Normal, or Fast before starting a round |
| Arrow keys or WASD | Steer |
| Space or Enter | Start, pause, resume, or retry |
| P | Pause or resume during play |
| R | Return to the start screen |
| Esc | Quit to DOS |

Fill all 1,560 cells to win with 1,556 points. Your best score lasts until you quit.

## License

[MIT](LICENSE)
