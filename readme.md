# Lucky Gavel

**Lucky Gavel** is a lightweight, zero-library World of Warcraft: Forever addon that celebrates your Auction House sales with an animated gavel toast popup, tracks incoming mailbox payouts with buff-style countdown bars, and logs sales, purchases, and crafting profits.

## Features
- **Animated Gavel Sale Popup:** Translucent toast notification showing the sold item, quantity, gross sale price, and estimated net payout (after the 5% faction AH cut). Automatically queues during combat and replays once combat ends.
- **Scrollable Payout Cooldown Bars:** Buff-style timers count down until your gold arrives in the mailbox, automatically syncing with your inbox and clearing once you loot the gold.
- **Smart Commodity Stacking:** Rapid sales of the same commodity combine into a single timer bar with a stack count badge and combined gold total.
- **Collapsible & Mini Mode:** Fold the timer list into a single summary header (`-`) or shrink it into a compact pill (`><`) showing only the soonest timer and total incoming gold.
- **AH Ledger & Craft Profit Tracker:** Logs AH sales and purchases across characters with **Today / 7d / All** filters. Create Craft Projects to tag purchased materials against sold crafted items and see net profit and margin %.
- **Full Customization:** Built-in **Options → AddOns → Lucky Gavel** menu with 6 color themes, 5 font styles, 16 alert sounds (+ custom SoundKit IDs or `.ogg`/`.mp3` files), independent scaling, opacity, row limits, and a draggable minimap icon.

## Slash Commands
- `/gavel options` — Open the AddOn Options panel
- `/gavel log` — Open the Sales, Purchases & Craft Profit ledger
- `/gavel move` — Unlock/lock the popup and timer list to drag into place
- `/gavel rows <1-25>` — Set visible timer rows before scrolling (default: 5)
- `/gavel scale <0.5-1.8>` — Scale popup and timers (or `scale toast` / `scale timers`)
- `/gavel alpha <0.25-1.0>` — Adjust toast opacity
- `/gavel collapse` / `/gavel shrink` — Toggle collapsed header or mini summary pill
- `/gavel empty` — Toggle hiding the timer list when no payouts are pending
- `/gavel theme <name>` / `/gavel font <name>` — Change theme or font
- `/gavel sound list` — View built-in alert sounds (`sound sale <name>`, `sound ready <name>`)
- `/gavel minimap` — Toggle the minimap icon
- `/gavel test` / `/gavel test scroll` / `/gavel test craft` — Preview features

## Installation
1. Download the latest release ZIP.
2. Extract the `LuckyGavel` folder into:
   `World of Warcraft\_forever_\Interface\AddOns\`
3. Restart the game or run `/reload`.