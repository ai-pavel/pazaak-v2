#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
tool="$HOME/Library/Developer/Toolchains/swift-6.4.4-RELEASE.xctoolchain/usr/bin"
sdk="$HOME/Library/org.swift.swiftpm/swift-sdks/swift-6.4.4-RELEASE_wasm.artifactbundle/swift-6.4.4-RELEASE_wasm/wasm32-unknown-wasip1"
export PATH="$tool:$PATH"
swiftc -module-cache-path "${TMPDIR:-/tmp}/paz-wasm" -target wasm32-unknown-wasip1 -sdk "$sdk/WASI.sdk" -resource-dir "$sdk/swift.xctoolchain/usr/lib/swift_static" -Xclang-linker -resource-dir="$sdk/swift.xctoolchain/usr/lib/clang" -static-stdlib -parse-as-library -Osize -whole-module-optimization -Xclang-linker -mexec-model=reactor -Xlinker --strip-all -Xlinker --export=pazaak -Xlinker --export=buffer native/Game.swift native/Modes.swift web/Bridge.swift -o web/game.wasm
