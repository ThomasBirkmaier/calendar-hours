---
id: 7b623eb9-55ee-41ea-b991-48a4cedc4c57
type: system-requirement
status: approved
title: Leave out other calendars
rationale: "Assumed: Some calendars never say anything about how the time is spent, and in a long list they hide the others."
requirement-type: functional
acceptance-criteria:
  - key: wz0d
    text: Given “Training” and “Garden” each hold an event of 2 h in this week, when the user leaves out “Garden”, then the week view of this week shows 2 h for “Training” and does not name “Garden”.
  - key: s891
    text: Given five other calendars hold timed events in this week and there is room for two of them, when the user leaves out two of the five, then the app shows two and that there is 1 more.
  - key: tmp0
    text: Given a week with 37.5 h of actual hours, 36 h of target hours and an attendance rate of 60 %, when the user leaves out “Garden”, then the week has the same actual hours, target hours and attendance rate.
  - key: f2sy
    text: Given “Garden” is left out, when the calendar “Choir” is added in the Calendar app with an event of 1 h in this week, then the week view of this week shows 1 h for “Choir”.
  - key: gj9q
    text: Given the user has left out “Garden”, when the user quits the app and opens it again, then “Garden” is a left-out calendar.
  - key: cd8t
    text: Given “Garden” is left out and holds an event of 2 h in this week, when the user brings it back, then the week view of this week shows 2 h for “Garden”.
  - key: tr0c
    text: Given “Garden” is left out, when the user gives it the calendar role work, then its timed events count as work events.
  - key: htcq
    text: Given “Garden” was left out before it got the calendar role work, when the user takes the calendar role away, then “Garden” is an other calendar.
  - key: yzmh
    text: Given “Training” and “Garden” are the only other calendars, when the user leaves out both, then the app shows no calendar hours of an other calendar.
  - key: bgr9
    text: Given “Birthdays” holds only all-day events, when the user opens the choice of the other calendars, then the app does not offer “Birthdays”.
  - key: srpr
    text: Given “Choir” holds a timed event only in the last calendar year, when the user opens the choice of the other calendars, then the app offers “Choir”.
  - key: yxh7
    text: Given the hours of the titles of “Garden” are open on the Mac, when the user leaves out “Garden” on the iPhone and iCloud has delivered the change to the Mac, then the Mac no longer shows “Garden”.
  - key: n26j
    text: Given “Garden” is left out, when it is deleted in the Calendar app, then the app names no calendar as missing and shows all numbers as before.
  - key: tp5y
    text: Given “Garden” is the only calendar without a calendar role that holds a timed event and is not left out, when the user opens the settings, then the app does not offer to leave it out.
  - key: v8h9
    text: Given no calendar has ever had a calendar role, when the user opens the app for the first time, then the settings do not ask about the other calendars, and once they are closed the app shows all of them.
  - key: bqsf
    text: Given iPhone and Mac use the same Apple Account and are not connected to the internet, when the user gives “Garden” the calendar role work on the iPhone and then leaves it out on the Mac, both are connected again and iCloud has delivered both changes, then “Garden” is a work calendar on both.
verification-method: test
refines:
  - { id: 42b4c459-872a-4088-8f07-0862dd596291, version: n2:dd3bb4e66066cf3d, title: See the hours of other calendars }
based-on:
  - { id: 43b53da7-4855-4cfc-abbb-f3a8c13c0b2f, version: n2:b39ea59c1e956e2c, title: Hour totals of other calendars }
  - { id: 8e2a7db1-aaf6-40af-9225-4a50ba08fa54, version: n2:8db6ac4097e38fbd, title: How calendars are assigned }
  - { id: 17aec322-ec68-4d4e-bff1-72390eca0f3d, version: n2:a5f93397399535ff, title: How settings are kept in step }
status-version: n2:eb1ade9cdf12b843
---

The system shall let the user leave out each other calendar that holds a timed event in the last, the current or the next calendar year, and bring back each left-out calendar. As long as no calendar is left out and fewer than two calendars can be left out, the system shall not offer this choice. A calendar with a calendar role is not a left-out calendar.
