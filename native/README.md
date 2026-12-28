# Pazaak for Apple Silicon, version 0.4

Quit any older version and open Pazaak.app in Finder. The main menu has four modes. The interface is in Russian, as in 2005; button names are given below with their meaning.

- Quick play («Быстрая игра») has no stakes and no statistics. «Выбрать колоду» (Choose deck) picks ten different cards for new matches.
- A match («Партия») lets you pick one of 15 opponents. Press «Стереть» (Clear) and enter a stake of 1 to 10,000 credits within your balance. The stake is taken at once and paid back double on a win.
- The championship («Чемпионат») lasts 15 days. The 1,000-credit entry may be borrowed. A win brings 300, first place another 3,000.
- The cup («Кубок») costs 5,000 credits. Win four best-of-three series to collect 50,000.

A match goes to three won sets. After the last set press «Итоги» (Results) to settle it, and «Завершить» (Finish) closes the results table. Esc or ⌘N opens the menu. Paid modes resume from the saved turn; in this version the cup can be paused too. The window and the Terminal share one profile, so run them one at a time or one will overwrite the other's progress. The profile is at ~/Library/Application Support/Pazaak/profile.json.

Click a card or press 1–4 to play it. The arrows under it change its sign or value. Space ends the turn and P stands. The Pazaak menu has the main menu (⌘N), the music from the original folder (⌘M) and the 2005 instructions, which also describe features of the original not yet carried over.

In the graphical edition music and sound start on. Separate switches at the bottom of the main menu remember the choice. The About window holds the acknowledgments from UnitAbout.dfm; in the text edition item 6 opens them. The text mode has no sound.

The text mode starts from native/Pazaak-Terminal.command. Without a graphical session and display the program picks this mode before calling NSApplication.shared.

## Build and tests

From the project root, on a Mac with the Swift tools, Python 3 and FFmpeg, run

```sh
./native/build.sh
./Pazaak.app/Contents/MacOS/Pazaak --test
```

The build uses the recovered BMPs and the original MP3. resources.py extracts 11 WAVs from UnitMain.dfm, skips the empty RIFF header before the music and decodes a copy of the track to PCM for AVFoundation; the original file stays unchanged. The app is signed ad hoc for local use. The self-tests cover the game logic and BMP reading. Checking the visuals needs an ordinary macOS graphical session.

## How it maps to the 2005 code

- Game.swift follows the order of checks in recovery/code.asm. At $47895C a random free position out of 40 is picked; here the deck is shuffled up front instead. $478C59 sets the conditions for standing after the deal. $479608 holds the turn loop, and $477EE2 gives a bust priority over nine cards.
- The gold card effects come from the strings at $473044–$4731E0 and the fragments at $479137–$479471. Values are compared with the positive 2, 4, 3 and 6.
- The opponent logic is partly recovered from $4796D4 and $47A033–$47A0BD. The scoring of options, the default decks and the alternation of the first move are reconstructed; they have not been compared with the running original.
- Board.swift uses the element layout of UnitMain.dfm. Deck choice and controls are adapted for the Mac. Windows saves are left alone.
- Modes.swift and Menu.swift implement the four modes from section 3 of the instructions and the UnitMain handlers. The code gave the starting balance ($469774), the entry fees ($476271, $476777) and the prizes ($47B0B8, $47B7A2, $47D8E4). The schedule is a round robin by rotation; on equal wins the lower participant number ranks higher. That is an assumption, as are the simulated matches, the opponents' preferences and the rating formula with weights 10, 50 and 100. The shop, multiple profiles and background tournaments are not there yet.
