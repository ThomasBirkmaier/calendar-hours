# Where the person is

There is one screen. `Place` is an anchor day, one value for what is open, one for what lies above it,
whether the rules lie above all of this, and whether days on site are counted. Week, month and year are
the periods around the anchor day, so they always agree. `Screen` changes the place and moves the
picture to it, see [Architecture](architecture.md).

## What is open

- Of the figures one is open at most. The titles of a calendar take the place of the list of all others.
  When they came from there, the list is open again after them.
- The titles of work are open like those of a calendar, `Place.Open.work`. When a work calendar goes missing they
  close.
- The list, a calendar and the titles of work stay open when the hours of a week, a month or a year are tapped,
  and go over to this length of time. The hours that are framed already lead one step back: from a month or a year
  to the week, and from the week to nothing. The list knows the calendar from which it has been opened,
  `Place.calendarOnStrip`, and leaves it on the strip.
- Of the titles one is open at most, `Place.title`, with its events. It closes with its calendar, with another
  length of time and in the frame in which the figures turn to another period. The only title of a period
  needs none of this, because it is always open.
- Above it lie the settings, with one question or none, or a day with its events, and never both. What
  lies below stays as it was, so it is there again when they go. On a phone a figure that is tapped below
  the settings closes them and opens.
- The events of a day lie as a sheet on the opened week. A tap on a figure beside it, or on the week that
  the strip already shows, takes only the sheet away, and the next one does what it always does. Only the
  settings open at once, because their button lies apart. In a list the events stand below their row and
  cover nothing, so there a tap opens at once as well, and so it does without an opened week.
- `Step.back` takes away one thing at a time, from above to below: the rules, the day, the question, the
  settings, one calendar or the titles of work, the list or the open figure. An open title goes with its
  calendar, so each step back is seen. `Step.close` takes away all that is open at once, and leaves only the
  week that is read.
- Who closes the settings on a phone comes to the present week, because every change can be read there. In a
  window the figures stay on show beside them, so the week that was read stays.
- Without days on site, neither a rate nor the remaining days can be open. When they end while a rate
  is open, the hours of the same month or year are, and in a week nothing. So the strip frames the same
  period, and the hours take the room with the movement that every other change has. The question for
  the goal closes as well.
- A calendar whose titles are open closes when it gets a role, is left out or goes from the device, also below
  the settings. The list from which it came is open then, as long as there is any other calendar. Once one is
  left out, those with only full days do not keep the list open. A year without an event closes nothing.
  While nothing is known of the calendars, nothing of them closes.
- The question for the other calendars closes when the settings can ask for none any more. The settings stay
  open.
- What is open for a week, a month or a year and is tapped for another length of time does not close, but
  goes over to this one.

## In a window on a Mac

- While the settings are open, a figure opens the question that it depends on, `Place.Open.basis`, and a
  second click closes it. Another week leaves them open, and so does an event that is read. A length of time
  that the menu asks for closes them.
- Where the days of the week always stand, `Place.open(in:)` says what the person reads: nil is read like the
  open hours of the week, the list of all calendars like the calendar from which it has been opened, and the
  titles of work, or a list without such a calendar, like the hours of the same period. `Step.back` passes over both. All of them are open again in the column. A tap on the hours of the week
  closes only what else is open, and one that would open the list turns to its next page.
- There a click reads one event, `Place.event`, in the row of its day. It stays while something else opens.
  `Step.back` ends it before all else. Another week, another calendar in the days, a row without it and the
  column end it as well. The events of a day have no sheet there.

## The day that is read

- When the strip reaches a week, the anchor is today if the week holds today, otherwise its Thursday.
  A day that is tapped shows its events and moves the anchor only to its week.
- A step to another month or year leads to the week of today if today lies there, otherwise to the week
  of its first Thursday. As long as the month or the year is open, it stays on show there, also when
  this week holds today and today still lies in the one before. Once it is closed, the week shows the
  month and the year of its own anchor.
- An open year stays on show in all weeks that touch it. From an open month, a tap on a week that it
  shares with another one can lead into that one.
- A month or a year is framed as all weeks that touch it, so none of its days is missing.
- Midnight changes only `today`. On another day than that of the last use, the app starts anew in the
  current week.
