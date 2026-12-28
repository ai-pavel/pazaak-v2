#!/bin/bash
cd "$(dirname "$0")/.." || exit 1
exec ./Pazaak.app/Contents/MacOS/Pazaak --console
