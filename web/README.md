# Pazaak in the browser

Open Pazaak.html in a current Safari, Chrome or Firefox. No server or network connection is needed. If the browser blocks the music from starting, click the page. For static hosting, unzip Pazaak-Web.zip and serve index.html unchanged.

This is the classic edition, with its Russian interface. It has quick play, a match with a stake, the championship and the cup. Quick play resumes from the saved turn; start a new one from «Колода» (Deck). To resume a paid match, pick its mode and press «Продолжить» (Continue). Press «Итоги» (Results) to collect the winnings. A new profile gets 1,000 credits. The cup entry is 5,000; the championship can be entered on credit.

Keys 1–4 play the hand cards, P stands and Space ends the turn. Esc opens the menu. Choose ten cards under «Колода» (Deck). The icons under the cards on the table change their sign and value before they are played.

Progress is kept in localStorage under the pazaak.web.v1 key, apart from the macOS profile. Open the game from the same place in the same browser. Under file:// saving depends on the browser's settings, and moving the file can start a new profile; a static server gives a fixed address. Do not play in two tabs at once.

## Rebuilding from the project root

You need Swift 6.4.4 from Swiftly, the matching WebAssembly SDK, Python 3, ImageMagick and the resources of a local Pazaak.app 0.4. The web build uses the same Game.swift and Modes.swift as macOS. Bridge.swift passes actions through the pazaak export and serializes the state for JavaScript. The module is gzipped and embedded in the HTML together with the graphics, sound effects, music and the original acknowledgments.

```sh
bash web/compile.sh
python3 web/build.py
```

## Checks

`make test` tests the Swift engine and checks that Pazaak.html matches the file in Pazaak-Web.zip. `make test-v2` tests the remaster's interface (it needs Node.js 22+ and jsdom 23).
