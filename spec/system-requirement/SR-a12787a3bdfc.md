---
id: 6556e959-5dde-4d85-b761-a12787a3bdfc
type: system-requirement
status: draft
title: Show hour totals of other calendars
rationale: The other calendars also hold maintained times, for example for training, whose extent is visible nowhere else.
requirement-type: functional
acceptance-criteria:
  - key: zbfw
    text: Given the calendar “Training” holds events on Tuesday 18:00–19:30 and on Saturday 09:00–12:00, when the week view of this week is shown, then it shows 4.5 h for “Training”.
  - key: jvz5
    text: Given the calendar “Training” holds events on Tuesday 18:00–19:00 and 18:30–19:30, when the week view of this week is shown, then it shows 1.5 h for “Training”.
  - key: x8nn
    text: Given the calendars “Training” and “Household” each hold an event of 1 h on Tuesday, when the week view of this week is shown, then it shows 1.0 h for “Training” and 1.0 h for “Household”.
  - key: xtm2
    text: Given the calendar “Training” holds only an all-day event in the week, when the week view of this week is shown, then it shows no total for “Training”.
  - key: khbm
    text: Given events exist only in the work calendar, the vacation calendar and a holiday calendar, when the week view of this week is shown, then it shows no calendar hours of an other calendar.
  - key: sj23
    text: Given the calendar “Training” holds events of 20 h in total in February 2027, when the month view of February 2027 is shown, then it shows 20.0 h for “Training”.
  - key: jt55
    text: Given the calendar “Training” holds events of 250 h in total in 2027, when the year view of 2027 is shown, then it shows 250.0 h for “Training”.
verification-method: test
refines:
  - { id: 42b4c459-872a-4088-8f07-0862dd596291, version: n2:dd3bb4e66066cf3d, title: See the hours of other calendars }
based-on:
  - { id: 43b53da7-4855-4cfc-abbb-f3a8c13c0b2f, version: n2:b1d0d76bbf357b19, title: Hour totals of other calendars }
  - { id: 1aa6fe3c-0ef6-48ea-9ffe-9ba770169753, version: n2:0279699630d1e232, title: What the views contain }
  - { id: 8e2a7db1-aaf6-40af-9225-4a50ba08fa54, version: n2:733e274da85be561, title: How calendars are assigned }
---

The system shall show in every view, for each other calendar with at least one timed event in the selected period, its calendar hours in this period.
