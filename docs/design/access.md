# Everyone and every window

## Large text

`Room.fits` says whether the picture has room for the text. As long as it has, everything above the strip
grows with the text, and air and the large figure give way first. The labels of the strip keep their size.

Above that the screen is a list that scrolls. It says the same, and VoiceOver speaks it from the top to the
bottom.

- One column from `left` to `right`, with the same hairlines in `line` between its groups. Texts have the
  weights and tones of the picture and the styles of the system, so they grow up to the largest size:

  | Size in the picture | Style |
  | --- | --- |
  | large figures | `.largeTitle`, medium |
  | 20 and 22 | `.title3` |
  | 17 | `.body` |
  | 15 | `.subheadline` |
  | 13 | `.footnote` |

- Each figure has a line of its own, below it what belongs to it: target, difference, remaining days. While
  hours are open, so has the time with the commute: in the week behind the difference, `.body` regular in
  `soft`, in the month and the year behind "Target today", `.footnote` regular in `soft`, and there not while
  a calendar or the titles of work are open. No text is shortened, it wraps. A unit such as "h" is no figure,
  so it stands behind its hours as long as both fit in one line.
- The small signs beside the texts grow with them up to 1.6 times: the dot of a calendar, the bars of its
  week, ticks and their boxes, the icons of the small buttons and the signs of the rules. Hairlines stay as
  thin as they are.
- The line of the week and the bars stand there as in the picture, over the whole width. The strip does
  not: two buttons lead back and on, as `Step.move` does, with the name of the period between them. They say
  "Previous Week" and "Next Week", or what else the strip would frame.
- What opens comes out right below its own figure or row, because in one column nobody looks for it further
  down: days, weeks, months, days on site, calendars with their titles, a title with its events. So the
  events of an open day stand between it and the next day. In the picture the days stand side by side, and
  there VoiceOver speaks all of them before the events, and what is open on the strip after all figures.
  Each is a row with its name on the left and its figure on the right, or below it when both do not fit.
- "Work" is a row above the calendars whenever it has titles to open. All of them stand there at any time, so no
  list opens here. The titles come out below their row, and the same row closes them.
- The settings are the same sentences. A sentence may take several lines, its words stay whole.
- The buttons at the bottom keep their places and their size. The system blurs the texts that go on below
  them, as it does at the top.

## VoiceOver

The order is that of the meaning, not of the place:

1. the week: name and dates, hours and target, difference, attendance rate, split;
2. what stands below its line: a missing calendar with its button, or the days off and their reasons; with
   the week open, each day, then the events of the day that is touched;
3. the month: hours and target, target up to today, attendance rate, remaining days, split;
4. the year in the same way;
5. the line of the other calendars, one button that says all of them with their hours and opens the list. In the
   list: the work and the calendars, each with the period, "Work, October", then "Close the list". With titles
   open: the open calendar, which leads to the list, its titles, and behind the open title its events, day by
   day, then "Close the titles". Of two with the same name each says its account, because on the screen nothing
   but a dot tells them apart: "Calendar, Home, October: 6 hours";
6. what is open on the strip: the days behind an attendance rate, the weeks of a month, the months of a
   year;
7. the strip;
8. "Go to Today" or the notices, "How it counts", "Calendars and rules".

- A figure and its target are one button with a full sentence, and it says whether it is open: "This week,
  12 to 18 October: actual 37.5 hours, target 36 hours". While it is open, the time with the commute stands
  right behind the actual hours, "actual 37.5 hours, with the commute 42 hours, target 36 hours", and has no
  stop of its own. In a page and a sheet of a Mac the week says it at all times, because it is seen there. The
  hairlines, bars and marks are silent, because the sentences say all of it.
- A title is a button that says whether it is open: "Fishing, 11.5 hours", or with a single event "Fishing,
  Saturday, 17 October, 3.75 hours". The only title of a period is a text. An event says its day, its title and
  its times: "Saturday, 17 October: Fishing from 06:00 to 09:45".
- The strip is one adjustable element. Its value is the week with its dates, "This week, 12 to 18 October".
  Up and down go a week, a month or a year on, whichever is framed. The action to escape is `Step.back`.
- An attendance rate says "This week, 12 to 18 October: 60 percent on site", and once a rate is open, its
  split follows: "This week, 12 to 18 October: 3 on site, 2 home".
  [Without days on site](without-on-site.md) no element says anything about them.
- A week or a month that is off as a whole has "–" on the strip, like every one without hours. VoiceOver says
  "off" for it, as beside its own figure. Of a week that two months share only the days in the open one
  count, so it names no others: "Week 40, 1 to 4 October: actual 6 hours".
- In the settings each sentence is spoken as a whole with its value. A question is a group; a choice says
  what speaks for it and whether it is selected. A calendar that is left out is not: "Garden, 45 hours this
  year". A "−" or "+" speaks the new value. "Start" says when it asks first: "Start, asks which holidays are
  off". "Privacy policy" and "Delete all settings" come last and are spoken as they are written, the first one
  as a link. Without access to the calendars they come behind the button and before the notices.
- The dots of the calendars are silent. With Differentiate Without Colour they need nothing more, because the
  name stands behind each.
- The panel "How it counts" takes the focus when it opens and gives it back to its button.

## An iPhone with a keyboard or a pointer

| Key | What it does |
| --- | --- |
| ← and → | one period back or on, as the strip frames it |
| Page Up and Page Down | four weeks back or on |
| Home, or ⌘T | to today |
| ↑ and ↓ on the strip | a longer or a shorter period |
| Escape | one step back, `Step.back` |
| Tab | from one figure to the next, also through the titles |
| Space | opens or closes a figure or a title |

- ⌘← and ⌘→ do the same as the arrows. With ⌘T they are the commands under "Go". The focus has the ring of
  the system.
- Page Up, Page Down, ↑ and ↓ rest while the settings, the panel "How it counts" or the events of a day are
  on show, and in the list for large text.
- A click does what a tap does. The touched box is filled while the button is down. Nothing changes when
  the pointer only passes.
- Two fingers on a trackpad or a wheel move the strip with the momentum of the system. A pinch changes the
  length of time.
- Glass reacts to a pressed button as to a finger.

## On a Mac

A window on a Mac has an arrangement for its width, see [Mac](mac.md). Its keys, its pointer, its menus and
what differs for VoiceOver stand in [Window on a Mac](mac-window.md). A Mac has no list for large text.
