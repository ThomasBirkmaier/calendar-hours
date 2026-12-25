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
  not: two buttons lead back and on, as `Step.move` does, with the name of the period between them. They say
  "Previous Week" and "Next Week", or what else the strip would frame.
- What opens comes out below its figure: days with their events, weeks, months, days on site, calendars
  with their events.
  Each is a row with its name on the left and its figure on the right, or below it when both do not fit.
- The settings are the same sentences. A sentence may take several lines, its words stay whole.
- The buttons at the bottom keep their places and their size.

## VoiceOver

The order is that of the meaning, not of the place:

1. the week: name and dates, hours and target, difference, attendance rate, split;
2. what stands below its line: a missing calendar with its button, or the days off and their reasons; with
   the week open, each day, then the events of the day that is touched;
3. the month: hours and target, target up to today, attendance rate, remaining days, split;
4. the year in the same way;
5. the other calendars, each with the period, and behind the open one its events, day by day; then "Show all
   calendars", where there are more than the two that the line always names, or "Close the list";
6. what is open on the strip: the days behind an attendance rate, the weeks of a month, the months of a
   year;
7. the strip;
8. "Go to Today" or the notices, "How it counts", "Calendars and rules".

- A figure and its target are one button with a full sentence, and it says whether it is open: "This week,
  12 to 18 October: actual 37.5 hours, target 36 hours". The hairlines, bars and marks are silent, because the
  sentences say all of it.
- The strip is one adjustable element. Its value is the week with its dates, "This week, 12 to 18 October".
  Up and down go a week, a month or a year on, whichever is framed. The action to escape is `Step.back`.
- An attendance rate says "This week, 12 to 18 October: 60 percent on site", and once a rate is open, its
  split follows: "This week, 12 to 18 October: 3 on site, 2 home".
- Every other calendar is spoken, also those that the line only counts. So what opens the list says no
  number. It is there for whoever sees the screen but cannot touch it, as with Switch Control.
- A week or a month that is off as a whole has "–" on the strip, like every one without hours. VoiceOver says
  "off" for it, as beside its own figure.
- In the settings each sentence is spoken as a whole with its value. A question is a group; a choice says
  what speaks for it and whether it is selected. A "−" or "+" speaks the new value.
- The panel "How it counts" takes the focus when it opens and gives it back to its button.

## An iPhone with a keyboard or a pointer

| Key | What it does |
| --- | --- |
| ← and → | one period back or on, as the strip frames it |
| Page Up and Page Down | four weeks back or on |
| Home, or ⌘T | to today |
| ↑ and ↓ on the strip | a longer or a shorter period |
| Escape | one step back, `Step.back` |
| Tab | from one figure to the next |

- ⌘← and ⌘→ do the same as the arrows. With ⌘T they are the commands under "Go". The focus has the ring of
  the system.
- A click does what a tap does. The touched box is filled while the button is down. Nothing changes when
  the pointer only passes.
- Two fingers on a trackpad or a wheel move the strip with the momentum of the system. A pinch changes the
  length of time.
- Glass reacts to a pressed button as to a finger.

## On a Mac

A window on a Mac has an arrangement for its width, see [Mac](mac.md). Its keys, its pointer, its menus and
what differs for VoiceOver stand in [Window on a Mac](mac-window.md). A Mac has no list for large text.
