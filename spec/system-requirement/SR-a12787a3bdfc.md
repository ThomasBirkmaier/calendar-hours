---
id: 6556e959-5dde-4d85-b761-a12787a3bdfc
type: system-requirement
status: draft
title: Show hour totals of other calendars
rationale: The other calendars also hold maintained times, for example for training, whose extent is visible nowhere else. In the order of the year each calendar keeps its place from week to week. On an iPhone and in a narrow window a single line leaves the room to the working hours.
requirement-type: functional
acceptance-criteria:
  - key: zbfw
    text: Given the calendar “Training” holds events on Tuesday 18:00–19:30 and on Saturday 09:00–12:00, when the week view of this week is shown, then it shows 4.5 h for “Training”.
  - key: jvz5
    text: Given the calendar “Training” holds events on Tuesday 18:00–19:00 and 18:30–19:30, when the week view of this week is shown, then it shows 1.5 h for “Training”.
  - key: x8nn
    text: Given the calendars “Training” and “Household” each hold an event of 1 h on Tuesday, when the week view of this week is shown, then it shows 1 h for “Training” and 1 h for “Household”.
  - key: xtm2
    text: Given the calendar “Training” holds only an all-day event in the week, when the week view of this week is shown, then it shows no total for “Training”.
  - key: khbm
    text: Given events exist only in the work calendar, the vacation calendar, a holiday calendar and a commute calendar, when the week view of this week is shown, then it shows no calendar hours of an other calendar.
  - key: x1cr
    text: Given the calendar “Training” holds events of 20 h in total in February 2027, when the user opens the actual hours of February 2027, then the app shows 20 h for “Training”.
  - key: v2kt
    text: Given the calendar “Training” holds events of 250 h in total in 2027, when the user opens the actual hours of 2027, then the app shows 250 h for “Training”.
  - key: fnyb
    text: Given “Training” has 100 h and “Household” 60 h in 2027 and a week of 2027 holds 1 h of “Training” and 3 h of “Household”, when the week view of this week is shown, then “Training” stands before “Household”.
  - key: yt6k
    text: Given “Training” and “Household” each have 60 h in 2027 and hold timed events in a week of 2027, when the week view of this week is shown, then “Household” stands before “Training”.
  - key: gzdt
    text: Given no number is open, five other calendars hold timed events in this week and there is room for two of them, when the week view of this week is shown, then the app shows the calendar hours of the two with the most calendar hours in the year and that there are 3 more.
  - key: s3gt
    text: Given five other calendars hold timed events in this week and the app shows two of them and that there are 3 more, when the user taps the number of the others outside a wide window, then the app shows all five with their calendar hours in this week.
  - key: x5mk
    text: Given five other calendars hold timed events in this week and there is room for two of them, when the user opens the calendar hours of the one with the fewest calendar hours in the year in the list of all five outside a wide window, then this calendar stands in the first place.
  - key: tdwg
    text: Given a wide window that shows two of five other calendars, those with the most calendar hours in the year, when the user opens the calendar hours of the one with the fewest in the menu bar, then this calendar stands in the first place.
  - key: vvr8
    text: Given two other calendars hold timed events in this week and there is room for both, when the week view of this week is shown, then the app shows the calendar hours of both and no number of others.
  - key: jxgb
    text: Given the calendar “Training” holds timed events in 2027 but none in a week of 2027, when the week view of this week is shown, then the app names “Training” without calendar hours.
  - key: hhwq
    text: Given the calendar “Training” holds an event of 1 h in this week, when the user opens the attendance rate of this week, then the app does not show the calendar hours of “Training” until the user closes the attendance rate again.
  - key: bzcg
    text: Given the calendar “Training” holds an event of 1 h in this week, when the user opens the actual hours of this week outside a wide window, then the app does not show the calendar hours of “Training” until the user closes the actual hours again.
  - key: w1q6
    text: Given the calendar “Training” holds an event of 1 h in this week, when the user opens the settings on an iPhone, then the app does not show the calendar hours of “Training” until the user closes them again.
  - key: ywk8
    text: Given a wide window with the actual hours of the month open and the calendar “Training” with 1 h in this week and 5 h in this month, when the user goes back to the hours of this week, then the app shows 1 h for “Training”.
  - key: fz4j
    text: Given a wide window, five other calendars with timed events in this week and room for two of them, when the user chooses the number of the others, then the app shows the next of them with their calendar hours in this week.
  - key: s3xx
    text: Given the calendar “Training” holds an event of 1 h in this week, when the user opens the settings on a Mac, then the app still shows 1 h for “Training”.
verification-method: test
refines:
  - { id: 42b4c459-872a-4088-8f07-0862dd596291, version: n2:dd3bb4e66066cf3d, title: See the hours of other calendars }
based-on:
  - { id: 43b53da7-4855-4cfc-abbb-f3a8c13c0b2f, version: n2:b1d0d76bbf357b19, title: Hour totals of other calendars }
  - { id: 1aa6fe3c-0ef6-48ea-9ffe-9ba770169753, version: n2:0279699630d1e232, title: What the views contain }
  - { id: 8e2a7db1-aaf6-40af-9225-4a50ba08fa54, version: n2:733e274da85be561, title: How calendars are assigned }
  - { id: c82b21cb-934c-4037-9637-b0fe0d490e6a, version: n2:a44e0bf455e84ba9, title: What a wide window on a Mac shows }
---

As long as neither the hours of a week nor an attendance rate nor the settings are open, the system shall show the calendar hours of the other calendars in the selected week. In a wide window only an open attendance rate takes their place, and on a Mac the settings never do. While the hours of a month or a year are open, the calendar hours are those of this month or this year. Each other calendar with a timed event in the selected week or the selected year is named, the one with the most calendar hours in this year first and those with the same calendar hours in the alphabetical order of their names. If they do not all fit, the system shows as many as fit and the number of the others, and all of them on request, in a wide window one part after the other. A calendar whose calendar hours are open is always among those shown, in the first place if it does not fit otherwise.
