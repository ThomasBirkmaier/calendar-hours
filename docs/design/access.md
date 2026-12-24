# Everyone and every window

## Large text

`Room.fits` says whether the picture has room for the text. As long as it has, everything above the strip
grows with the text, and air and the large figure give way first. The labels of the strip keep their size.

Above that the screen is a list that scrolls. It says the same, in the order in which VoiceOver speaks it.

- One column from `left` to `right`, with the same hairlines in `line` between its groups. Texts have the
  weights and tones of the picture and the styles of the system, so they grow up to the largest size:

  | Size in the picture | Style |
  | --- | --- |
  | large figures | `.largeTitle`, medium |
  | 20 and 22 | `.title3` |
  | 17 | `.body` |
  | 15 | `.subheadline` |
  | 13 | `.footnote` |

- Each figure has a line of its own, below it what belongs to it: target, difference, remaining days. No
  text is shortened, it wraps.
- The line of the week and the bars stand there as in the picture, over the whole width. The strip does
  not: two buttons lead back and on, as `Step.move` does, with the name of the period between them.
- What opens comes out below its figure: days with their events, weeks, months, days on site, calendars
  with their events.
  Each is a row with its name on the left and its figure on the right, or below it when both do not fit.
- The settings are the same sentences. A sentence may take several lines, its words stay whole.
- The buttons at the bottom keep their places and their size.

## VoiceOver

The order is that of the meaning, not of the place:

1. the week: name and dates, hours and target, difference, attendance rate, split;
2. what stands below its line: a missing calendar or a notice, each with its button, or the days off and
   their reasons; with the week open, each day, then the events of the day that is touched;
3. the month: hours and target, target up to today, attendance rate, remaining days, split;
4. the year in the same way;
5. the other calendars, each with the period, then "2 more calendars" or "Close the list"; behind the open
   one its events, day by day;
6. what is open on the strip: the days behind an attendance rate, the weeks of a month, the months of a
   year;
7. the strip;
8. "Go to today", "How it counts", "Calendars and rules".

- A figure and its target are one button with a full sentence, and it says whether it is open: "This week,
  37.5 hours of 36 hours". The hairlines, bars and marks are silent, because the sentences say all of it.
- The strip is one adjustable element. Its value is the week with its dates and figures. Up and down go a
  week, a month or a year on, whichever is framed. The action to escape is `Step.back`.
- An attendance rate speaks its split too: "This week on site: 60 percent, 3 on site, 2 home".
- In the settings each sentence is spoken as a whole with its value. A question is a group; a choice says
  what speaks for it and whether it is selected. A "−" or "+" speaks the new value.
- The panel "How it counts" takes the focus when it opens and gives it back to its button.

## Keys

| Key | What it does |
| --- | --- |
| ← and → | one period back or on, as the strip frames it |
| Page Up and Page Down | four weeks back or on |
| Home, or ⌘T | to today |
| ↑ and ↓ on the strip | a longer or a shorter period |
| Escape | one step back, `Step.back` |
| Tab | from one figure to the next |

⌘← and ⌘→ do the same as the arrows and stand in the menu "Go" with ⌘T. The focus has the ring of the
system.

## Pointer

- A click does what a tap does. The touched box is filled while the button is down. Nothing changes when
  the pointer only passes.
- Over the strip the pointer is an open hand, and a closed one while it drags.
- Two fingers on a trackpad or a wheel move the strip with the momentum of the system. A pinch changes the
  length of time.
- Glass reacts to a pressed button as to a finger.

## Window on a Mac

There is one window. The picture is the same as on the iPhone and follows the width and the height of the
window through `Room`: columns and strip get wider, the figures grow with the height up to their largest
size.

- The picture below the title bar opens with 440 × 840. It is at least 390 wide and 620 high, so it always
  fits at the default text size. The window is higher by its title bar, which lies outside of the safe
  area.
- The background is `ground` up to the upper edge. The title bar has no line and no title, and the picture
  begins below its buttons.
- The buttons of the app stay in the lower corners, "Today" in the middle.
- A wide window shows more weeks. A year is spread over the width as far as `Design.Strip.weekInYear`
  allows. Hours and days on site keep the widths of their columns on the right, so the bars of the hours
  get longer.
- Two pixels stand for a point on many displays. `Pixels` then makes a line of `Design.Line.now` 1.5 wide.
