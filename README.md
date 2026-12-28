# 🃏 Pazaak · Smuggler’s Moon

<p align="center">
  <a href="https://ai-pavel.github.io/pazaak-v2/">
    <img src="assets/social-preview.jpg" alt="Pazaak · Smuggler’s Moon — a 9, a +5 and a +6 make twenty above a moonlit city" width="800">
  </a>
</p>

<p align="center">
  <a href="https://ai-pavel.github.io/pazaak-v2/"><strong>Play the remaster</strong></a>
  &nbsp; · &nbsp;
  <a href="https://ai-pavel.github.io/pazaak-v2/pazaak-v1/">Play the classic edition</a>
  &nbsp; · &nbsp;
  <a href="docs/guide-ru.md">По-русски</a>
</p>

You're sitting on **19**. Your opponent has already stood on **19**.
Spend your last +1 to take the set, or keep it for the next one?

Pazaak is a two-player card game from *Star Wars: Knights of the Old Republic*.
Get closer to **20** than your opponent without going over. Win three sets
to take the match. The catch is that your four hand cards have to last
the whole match.

This project began with a Windows game that German T. and Revan worked on
in 2005. Two decades later, the surviving Delphi executable still held the
window layouts, card art, sound effects and even the original acknowledgments.
We recovered those resources and rebuilt the rules in Swift. Both browser
editions run the same engine compiled to WebAssembly.

## Choose an edition

| | [Smuggler’s Moon](https://ai-pavel.github.io/pazaak-v2/) | [Classic](https://ai-pavel.github.io/pazaak-v2/pazaak-v1/) |
| --- | --- | --- |
| Interface | Redesigned table, portraits and mobile controls | Reconstructed 2005 layout and artwork |
| Language | English and Russian | Russian |
| Music | *Smuggler’s Moon* remix | Original game music |
| Offline | Installable PWA or local HTML | Local HTML |

Choose **Classic version** in the remaster to visit the old table.
From the classic home screen, **‹ Меню** takes you back to the remaster.
The classic edition is a browser reconstruction. The original Windows
executable is not distributed here.

## At the table

Each set starts with a shuffled deck of forty cards, four of each value
from 1 to 10. At the start of your turn you draw automatically. You may
then play one card from your hand, even if you just went over 20.

| Action | Control |
| --- | --- |
| Play a hand card | Click or tap it, or press **1–4** |
| Change a card before playing | **±** flips its sign and **1/2** changes its value |
| End your turn and stay in play | **End turn** or **Space** |
| Lock your score for this set | **Stand** or **P** |
| Return to the menu | **Esc** |
| Collect winnings or advance a tournament | **Results** after the deciding set |

At 20 you stand automatically. Nine cards totaling 20 or less win the
set outright. A draw sends you to another set unless a tie-breaker decides it.

### Build a side deck

Choose ten cards before a match. Four are dealt to your hand. In addition
to positive, negative and reversible cards from 1 to 6, there are five gold cards.

| Card | Effect |
| --- | --- |
| ±1T | Add or subtract one and win a tie |
| D | Double the previous card |
| 2&4 | Turn your positive twos and fours negative |
| 3&6 | Turn your positive threes and sixes negative |
| ±1/2 | Choose +1, −1, +2 or −2 |

## Four ways to play

You start with **1,000 credits** and a roster of 15 opponents.

| Mode | Stakes and format |
| --- | --- |
| Quick play | Practice for free. Your rating stays put. |
| Wager match | Pick an opponent and stake 1 to 10,000 credits, up to your balance. |
| Championship | Meet every opponent once over 15 days. Entry costs 1,000 and you can borrow it. Earn 300 per win and 3,000 extra for first place. |
| Cup | Pay 5,000 to enter a 16-player knockout. Win two matches in each of four rounds to claim 50,000. |

## Saves and offline play

Each edition keeps a separate profile in browser local storage. Use the
same browser and site address to resume. Clearing site data removes the
profile. Browser and Mac saves are separate.

Open the remaster online once and let it finish loading. Use **Install game**
when offered, or the browser's install menu. Music may need a click or tap
before the browser allows it to start.

## Run locally

Open `index.html` in a modern browser, or serve the checked-in site with
Python 3.9 or newer and Make.

```sh
make pages
python3 -m http.server 8000 --bind 127.0.0.1 --directory _site
```

Visit [localhost:8000](http://localhost:8000/). For a fresh build from
Swift on macOS, see the [WebAssembly setup](web/README.md) and
[Mac build notes](native/README.md).

| Command | Purpose |
| --- | --- |
| `make run-v2` / `make run-v1` | Build and open a browser edition on macOS |
| `make run` / `make console` | Launch the native Mac app or terminal edition |
| `make build` | Rebuild the Mac app, WebAssembly and both browser editions |
| `make test` | Test the Swift engine and compare native and WebAssembly turns |
| `make test-pages` | Stage the site and check the manifest and offline cache with Node.js |
| `make test-ui test-v2 test-storage` | Run browser simulations with Node.js and jsdom 23 |

GitHub Actions deploys the checked-in site on pushes to `main`. After
editing the source, run `make v2` and commit the updated HTML, icons,
manifest and service worker alongside the source.

## Project map

- [native/](native/) — shared rules, tournaments and Mac application
- [web/](web/) — Swift–JavaScript bridge and classic interface
- [v2/](v2/) — remastered interface, soundtrack and offline support
- [recovery/](recovery/) — recovered Delphi forms, selected graphics and reconstruction notes
- [2005 player guide](recovery/Readme-2005.txt) — original Russian instructions
- [Sabacc Tournament](https://github.com/ai-pavel/sabacc-v2) — another card game from the same era

## Credits

- Original Pazaak v2.0, 2005 — **German T. (Герман Т.)**, with **Revan** credited for his work on the second version.
- The original credits also thank **Maxim Grebennikov**.
- Browser and Mac reconstruction — [AI Pavel](https://github.com/ai-pavel).
- Remaster music — *Smuggler’s Moon*. The [lounge](v2/assets/scene-prompt.txt) and [cover](assets/social-preview-prompt.txt) were created with AI assistance.

## Disclaimers

This is an unofficial, non-commercial fan project. It is not affiliated
with, endorsed by or sponsored by Lucasfilm, Disney, BioWare, Obsidian
Entertainment or their affiliates.

Star Wars, Knights of the Old Republic and related names and marks belong
to their respective owners. The 2005 game used graphics and sounds from
*Star Wars: Knights of the Old Republic II — The Sith Lords*. The original
credits acknowledge © 2004, 2005 Lucasfilm Entertainment Company Ltd.
Rights in third-party artwork, music, sound effects and other materials
remain with their respective rights holders.

The reconstruction makes some approximations, particularly in opponent
strategy, ratings and simulated tournament results. The original shop and
multiple player profiles are absent. Credits are fictional, have no cash
value and cannot be exchanged for money.
