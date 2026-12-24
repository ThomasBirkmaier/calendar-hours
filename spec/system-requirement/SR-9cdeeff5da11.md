---
id: a432b704-3545-4581-8098-9cdeeff5da11
type: system-requirement
status: draft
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
verification-method: test
refines:
  - { id: 53e6f25d-a289-415f-b54b-5fbb78834e8d, version: n2:219de5803908ccd9, title: See working hours against the weekly target }
based-on:
  - { id: e54624a4-52fa-4db1-97df-2ccdc3026727, version: n2:e41d8bd42fe6f61a, title: How working hours are counted }
---

The system shall show the actual hours, the target hours and the calendar hours of a week, a month or a year rounded to 0.1 h, with 0.05 h rounded up, and a whole number of hours without a decimal place.
