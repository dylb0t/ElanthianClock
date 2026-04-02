# ElanthianClock

A macOS SwiftUI menu bar app that shows Elanthian calendar time instead of local clock time.

## What it does
- Displays a live Elanthian clock in the macOS menu bar
- Opens a floating widget-style window with the current Elanthian date/time
- Lets you set a custom anchor in Settings so the calendar can be aligned to a fresh in-game `TIME` reading

## Important note about accuracy
The conversion ratios are canonical:
- 1 roisan = 1 Earth minute
- 1 Elanthian day = 6 Earth hours
- 1 andaen = 4 Elanthian days = 1 Earth day
- 1 month = 40 Elanthian days = 10 Earth days
- 1 year = 400 Elanthian days = 100 Earth days

The repository you linked was empty when I checked it, so this package is a fresh starter app. It ships with a default anchor based on an older timestamped example, which makes it usable immediately but not guaranteed to match the live DragonRealms clock exactly.

For exact alignment, open **Settings** and enter:
1. the real-world date/time when you ran `TIME`
2. the Elanthian year
3. the Elanthian day-of-year shown by `TIME`
4. the roisaen-of-day value matching the current anlas/time

## Open in Xcode
1. Open `Package.swift` in Xcode
2. Let Xcode resolve the package
3. Run the `ElanthianClock` executable target on **My Mac**

## Suggested next improvements
- add a proper WidgetKit desktop widget target
- add a parser for pasted `TIME` output
- add custom themes matching Genie/DragonRealms styling
- add an app icon and signed app bundle
