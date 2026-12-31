---
id: a432b704-3545-4581-8098-9cdeeff5da11
type: system-requirement
status: approved
title: Round the shown hours
rationale: "Assumed: Steps of six minutes are fine enough to follow a week and short enough to read at a glance. A zero after the decimal sign tells the user nothing."
requirement-type: functional
acceptance-criteria:
  - key: d643
    text: Given a work event on Monday 09:00–09:02 as the only event of the week, when the week view of this week is shown, then it shows 0 h of actual hours.
  - key: j0ny
    text: Given work events of 22 h 14 min in total in a week, when the week view of this week is shown, then it shows 22.2 h of actual hours.
  - key: hf57
    text: Given work events of 22 h 15 min in total in a week, when the week view of this week is shown, then it shows 22.3 h of actual hours.
  - key: sp09
    text: Given work events of 35 h 58 min in total in a week, when the week view of this week is shown, then it shows 36 h of actual hours, without a decimal place.
  - key: ft6c
    text: Given work events of 22 h 15 min in total in February 2027 as the only ones in 2027, when the month view of February 2027 and the year view of 2027 are shown, then both show 22.3 h of actual hours.
  - key: sygc
    text: Given the calendar “Training” holds one event of 4 h 15 min in a week, when the week view of this week is shown, then it shows 4.3 h for “Training”.
  - key: vxyv
    text: Given a weekly target of 38.4 h from January 2027, no day off and today is Monday, 1 February 2027, when the month view of February 2027 is shown, then it marks 7.7 h of the 153.6 h of target hours.
  - key: t0kr
    text: Given a work event 08:00–12:00 and a commute event 07:57–08:00 on Monday as the only events of the week, when the user opens the actual hours of this week, then the app shows 4.1 h with the commute.
  - key: jd49
    text: Given no calendar has the calendar role commute and the current month has 12 h 30 min of actual hours, when the round widget of the month and the year is refreshed, then it shows 13 h for the month.
verification-method: test
refines:
  - { id: 53e6f25d-a289-415f-b54b-5fbb78834e8d, version: n2:219de5803908ccd9, title: See working hours against the weekly target }
based-on:
  - { id: e54624a4-52fa-4db1-97df-2ccdc3026727, version: n2:fd7119b0ef6f4bc0, title: How working hours are counted }
status-version: n2:1b109351c0820b89
---

The system shall show the actual hours, the time with the commute, the target hours, the target hours up to today and the calendar hours of a week, a month or a year rounded to 0.1 h, with 0.05 h rounded up, and a whole number of hours without a decimal place. A round widget shows whole hours from 10 h on, with half an hour rounded up. Where a year shows the hours of its months side by side, [Show the parts of month and year](reqseq:470e716a-a683-4815-bd9f-1f80bd1043c4?version=n2:9277c50269802b34) applies.
