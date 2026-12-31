---
id: dc194e31-3f2b-4d10-8a6c-07caefd9bcf7
type: system-requirement
status: approved
title: Leave out days on site without a commute calendar
rationale: "For somebody to whom days on site mean nothing, the attendance rate is a field without a use, and its room is better given to the hours. Assumed: Whoever chooses no commute calendar does not want to count days on site."
requirement-type: functional
acceptance-criteria:
  - key: b42d
    text: Given no calendar has the calendar role commute and a week has work events from Monday to Friday, when the week view, the month view and the year view are shown, then none of them shows an attendance rate.
  - key: wqmj
    text: Given no calendar has the calendar role commute, when the week view, the month view and the year view are shown, then the hours also take the room in which the attendance rates stand otherwise.
  - key: rz93
    text: Given no calendar has the calendar role commute and an on-site goal of 60 % is set, when the month view of the current month is shown, then it shows neither the on-site goal nor remaining on-site days.
  - key: tdjk
    text: Given no calendar has the calendar role commute and a work event is on Monday from 08:00 to 12:00, when the user opens the actual hours of this week, then the app shows 4 h for Monday and neither that it is a day on site nor that it is a day at home.
  - key: c402
    text: Given no calendar has the calendar role commute and a week has work events from Monday to Friday, when the app or a widget draws the days of this week, then it draws all five in the same way.
  - key: ktj8
    text: Given no calendar has the calendar role commute and work events are in the current week, when the medium widget is refreshed, then it shows no attendance rate for the week, the month and the year.
  - key: w4qf
    text: Given no calendar has the calendar role commute and an on-site goal of 60 % is set, when the user opens the settings, then they show no on-site goal.
  - key: fmvz
    text: Given no calendar has the calendar role commute, when the user opens the explanation how the app counts, then it says nothing about days on site and days at home.
  - key: nnc0
    text: Given no calendar has the calendar role commute and the work event “Project work” is on Monday, 11 January 2027, from 08:00 to 12:00, when VoiceOver comes to this Monday in the opened actual hours of the week, then it speaks the date, 4 hours and the event, and neither that the day is on site nor that it is at home.
  - key: qtmy
    text: Given “Commute” is the only calendar with the calendar role commute and the week view shows an attendance rate of 40 %, when the user takes its calendar role away, then the week view shows no attendance rate.
  - key: mngk
    text: Given no calendar has the calendar role commute, when the app is started, then it shows nothing about days on site from the start on, also before it has read the calendars.
  - key: zw25
    text: Given no calendar has the calendar role commute and a Monday is not a day off and has no work event, when the user opens the actual hours of this week, then the app shows that this Monday holds no work event, and says nothing about a commute.
  - key: pp5s
    text: Given no calendar has the calendar role commute, when the user opens the actual hours of a week, then the app shows no time with the commute.
verification-method: test
refines:
  - { id: c2d2455a-150b-43ad-9f1f-af837fe64252, version: n2:669b48c02e47eb78, title: See days on site only when I use them }
based-on:
  - { id: 5518ea74-280c-42c3-9cf4-69ab7e782998, version: n2:81c7a8cb1ffc3c14, title: How the attendance rate is calculated }
  - { id: 5f0262f6-47f7-4ffc-af08-a6aed3f50d45, version: n2:642704b475a902db, title: Days on site are optional }
status-version: n2:395ef670d41f26d0
---

As long as no calendar has the calendar role commute, the app and its widgets shall show nothing about days on site and leave no empty place for it. Only the settings say that the app does not count days on site, and what a commute calendar does.
