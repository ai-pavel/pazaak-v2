#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
contents=Pazaak.app/Contents
res="$contents/Resources"
mkdir -p "$contents/MacOS" "$res"
swiftc -module-cache-path "${TMPDIR:-/tmp}/pazaak-modules" native/{Game,Sound,Modes,Menu,Board,Console,main}.swift -o "$contents/MacOS/Pazaak"
cp native/Info.plist "$contents/"
python3 native/resources.py "$res"
cp recovery/bitmaps/PZ_{BG_GAME,BG_MENU,CARD_*,WIN,ROT_PN,ROT_NOM}.bmp "$res/"
cp recovery/Readme-2005.txt "$res/Rules.txt"
codesign --force --sign - Pazaak.app
codesign --verify --strict Pazaak.app
