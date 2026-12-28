# Pazaak v2.0: a partial decompilation

The subject is Pazaak.exe (SHA-256 afb5df84fb4790010d05b4ed3480565434de1a5f112f72b53aef4a1e743cec5e). The unpacked data holds the Borland Delphi RTL, the PACKAGEINFO unit list, the VCL forms and the method tables. The exact compiler version has not been established. The game was not run.

## Where to start

- Readme-2005.txt: the original Russian instructions, in UTF-8.
- forms/UnitMain.dfm: the main window, its component properties and event bindings. The other seven windows are next to it. Their text is in UTF-8 for reading; an old Delphi may need the encoding converted back and the DelphiX and ImageMouse components installed.
- methods.tsv: 80 method names from the Delphi tables with their virtual addresses. Every handler reference in the forms has been checked against them, ignoring case.
- code.asm: a linear x86 disassembly listing with method labels and the strings of strings.tsv. The CODE section also holds data that objdump decodes as instructions; decoding restarts at every known entry point.
- RecoveredTurn.pas: hand-recovered fragments of TFormMain. Fields and helper procedures are named by what they do. The double-click event takes the Tag directly. Abstract methods mark the remaining dependencies on the interface and the game logic.
- resources: the 186 original resources, named type_name_language.bin. Binary forms have the 10_TFORM prefix. bitmaps holds 138 images with BMP headers added.
- image.bin: the sections in memory after decompression, with relative jumps restored. An address in the listing minus $400000 gives the file offset. Headers and import bindings were not restored for running it.

## A turn of play

In UnitMain.dfm the «Пас» (Stand) button calls btn_pasClick ($479690). It calls Stand ($47ABB4), then btn_endClick ($479608). When the player stands, the handler repeats the opponent's turn recursively until the set ends. The bust check compares strictly with 20. The play-a-card procedure at $47953D has a separate check for exactly 20 that calls Stand.

Worth a closer look next: $4796A8 (the opponent's turn), $477EA8 (the end of a set), $4787F4 (the start of a turn) and $478E18 (playing a card). What these procedures do is inferred from their calls. There is no complete source project yet.

## Redoing the extraction

From the recovery folder, for this exact EXE, Python 3 and LLVM objdump on macOS recreate the image, the resources and the listing. The commands overwrite their earlier results.

```sh
python3 unpack.py
python3 extract.py
python3 index_code.py
```

Checking the recovered fragment with Free Pascal 3.2.4 uses a mock opponent and interface. It tests the branches, without comparison against the running game.

```sh
build=$(mktemp -d)
fpc -FU"$build" -FE"$build" CheckTurn.pas && "$build/CheckTurn"
```
