---
id: 1b0ba8da-81df-4781-b9cc-eb5ae3eec25f
type: system-requirement
status: approved
title: Show the events of an other calendar
rationale: The totals of the other calendars should be as easy to check as the working hours.
requirement-type: functional
acceptance-criteria:
  - key: jcr4
    text: Given the calendar “Training” holds “Run” on Tuesday 18:00–19:30 and “Ride” on Saturday 09:00–12:00, when the user opens the calendar hours of “Training” in the week view outside a wide window and chooses “Run”, then the app shows Tuesday with 18:00 to 19:30.
  - key: tb2h
    text: Given a wide window and the calendar “Training” with “Run” on Tuesday 18:00–19:30, when the user opens the calendar hours of “Training” in the week view and chooses “Run” on this Tuesday, then the app shows “Run” with 18:00 as its start and 19:30 as its end.
  - key: hy0s
    text: Given the calendar “Training” also holds an all-day event “Rest week”, when the user opens the calendar hours of “Training” in the week view, then the app does not show “Rest week”.
  - key: nt2h
    text: Given a wide window with the actual hours of February 2027 open and the calendar “Training” with “Run” on 2 February and “Ride” on 9 February 2027, when the user opens the calendar hours of “Training” and goes to the week from 8 to 14 February 2027, then the days show “Ride” and not “Run”.
  - key: nbvb
    text: Given the work calendar holds “Focus” on Tuesday, 2 February 2027, 08:00–12:00 and “Review” on another day of this month, when the user opens the titles of work with the actual hours of February 2027 open outside a wide window and chooses “Focus”, then the app shows 2 February with 08:00 to 12:00.
  - key: ckb2
    text: Given the calendar “Training” holds “Run” and “Ride” in the week and the app shows the events of “Run” outside a wide window, when the user chooses “Run” again, then its events are gone.
  - key: n42d
    text: Given the calendar “Training” holds in a week only “Run” on Tuesday and on Thursday, each 18:00–19:00, when the user opens the calendar hours of “Training” in the week view outside a wide window, then the app shows Tuesday and Thursday with their times.
verification-method: test
refines:
  - { id: af2a9c18-772c-44c3-830a-f594f1c191e7, version: n2:849dad16f0258b05, title: See what a number is made of }
  - { id: 42b4c459-872a-4088-8f07-0862dd596291, version: n2:dd3bb4e66066cf3d, title: See the hours of other calendars }
based-on:
  - { id: 43b53da7-4855-4cfc-abbb-f3a8c13c0b2f, version: n2:b39ea59c1e956e2c, title: Hour totals of other calendars }
  - { id: 1aa6fe3c-0ef6-48ea-9ffe-9ba770169753, version: n2:31a09453ce42bd06, title: What the views contain }
  - { id: c82b21cb-934c-4037-9637-b0fe0d490e6a, version: n2:b11c4aca83bcb97b, title: What a wide window on a Mac shows }
status-version: n2:a6408e2532d8f034
---

The system shall show on request the title, start time and end time of each event that counts towards the calendar hours of an other calendar or the hours of a title of work in the selected period. In a wide window the days of the selected week show them. The events of the other weeks of a month or a year stand there as soon as the user goes to these weeks.
