---
id: 982f3f51-514f-4ebb-a69b-e99f88cf8e8b
type: system-requirement
status: approved
title: Offer round widgets for several periods
rationale: Beside the rectangular widget the week would stand there twice, and without it the week would be absent.
requirement-type: functional
acceptance-criteria:
  - key: f67v
    text: Given “Commute” has the calendar role commute, the current month has 12 attendance days and 20 recorded days and the current year 144 attendance days and 227 recorded days, when the round widget of the month and the year is refreshed, then it shows an attendance rate of 60 % for the month and of 63 % for the year.
  - key: zn99
    text: Given “Commute” has the calendar role commute, the current week has 3 attendance days and 5 recorded days, the current month 12 and 20 and the current year 144 and 227, when the round widget of the week, the month and the year is refreshed, then it shows attendance rates of 60 % for the week, 60 % for the month and 63 % for the year.
  - key: vwm4
    text: Given no calendar has the calendar role commute and the current month has 152.8 h of actual hours and the current year 1,427.3 h, when the round widget of the month and the year is refreshed, then it shows 153 h of actual hours for the month and 1,427 h for the year.
  - key: p0r3
    text: Given no calendar has the calendar role commute and the current week has 25 min of actual hours, when the round widget of the week, the month and the year is refreshed, then it shows 0.4 h of actual hours for the week.
  - key: fq8m
    text: Given “Commute” has the calendar role commute and “Vacation” has the calendar role vacation and is missing in the device calendar, when a round widget with several periods is refreshed, then it shows that a calendar is missing and no number.
  - key: hj23
    text: Given VoiceOver is on, “Commute” has the calendar role commute, the current month has an attendance rate of 60 % and the current year one of 63 %, when VoiceOver comes to the round widget of the month and the year, then it speaks the month with 60 percent and the year with 63 percent as attendance rates.
  - key: tzk3
    text: Given VoiceOver is on, no calendar has the calendar role commute and the current month has 152.8 h of actual hours, when VoiceOver comes to the round widget of the month and the year, then it speaks 152.8 hours as the actual hours of the month.
verification-method: test
refines:
  - { id: 6fa0c002-acad-4fa5-b0ef-77adf8d013bd, version: n2:65cc41c68c3e0653, title: "On iPhone, on Mac and in the widget" }
  - { id: 0626a311-37b1-48a0-a267-d914c6de9bcc, version: n2:2490e01cfa227e36, title: Evaluate the share of days at home and on site }
based-on:
  - { id: 6a13ceff-1827-4eb9-92cd-1b6670f677db, version: n2:ed63a2df0fadbbb1, title: What the widget contains and where it is }
  - { id: 5f0262f6-47f7-4ffc-af08-a6aed3f50d45, version: n2:642704b475a902db, title: Days on site are optional }
  - { id: 5518ea74-280c-42c3-9cf4-69ab7e782998, version: n2:81c7a8cb1ffc3c14, title: How the attendance rate is calculated }
status-version: n2:4b256f820af84e18
---

The system shall offer two round widgets for the Lock Screen of the iPhone, one for the current month and the current year, and one for the current week, the current month and the current year. As long as at least one calendar has the calendar role commute, they show the attendance rate of each of these periods, otherwise its actual hours, from 10 h on as whole hours. VoiceOver speaks these hours rounded to 0.1 h.
