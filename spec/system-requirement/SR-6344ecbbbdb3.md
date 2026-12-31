---
id: 99a4dada-6b65-4213-98d0-6344ecbbbdb3
type: system-requirement
status: approved
title: Show the weekdays without a record
rationale: Only the days show why a goal is within reach or not. The place before or after today already tells an open day from a past one.
requirement-type: functional
acceptance-criteria:
  - key: v2t3
    text: Given “Commute” has the calendar role commute, an on-site goal of 60 % and a current month with 8 recorded days, 4 of them attendance days, 2 past weekdays without an event and 10 open days, when the user opens the attendance rate of this month, then the app shows 4 weekdays as on site, 4 as at home, and 2 before today and 10 from today on without a record.
  - key: n398
    text: Given a commute calendar, an on-site goal of 60 %, 3 remaining on-site days in the current month and a past weekday of this month whose only event is the all-day event “Trade fair” in the work calendar, which is no sick title, when the user opens the attendance rate of this month, then the app shows this weekday without a record.
  - key: g392
    text: Given VoiceOver is on, a commute calendar and a current month with a past weekday and a later weekday without an event, when VoiceOver comes to these two days in the opened attendance rate of this month, then it speaks that the first was not recorded and that nothing is planned on the second.
  - key: wkmw
    text: Given a commute calendar, an on-site goal of 60 % that the current month has reached and a later weekday of this month without an event, when the user opens the attendance rate of this month, then the app shows this weekday without a record.
verification-method: test
refines:
  - { id: af2a9c18-772c-44c3-830a-f594f1c191e7, version: n2:849dad16f0258b05, title: See what a number is made of }
  - { id: 053d369c-adb2-4a83-835e-68e59db545de, version: n2:0df4af5b774b5193, title: Reach a goal for days on site }
based-on:
  - { id: 1aa6fe3c-0ef6-48ea-9ffe-9ba770169753, version: n2:31a09453ce42bd06, title: What the views contain }
  - { id: c857e139-ddbb-4eb5-9941-1a37d8674f89, version: n2:fee7df2d44c2e835, title: How the on-site goal works }
  - { id: 5f0262f6-47f7-4ffc-af08-a6aed3f50d45, version: n2:642704b475a902db, title: Days on site are optional }
status-version: n2:8cbc105ff11eb513
---

The system shall show, together with the attendance rate of a month that the user opens, each weekday of this month that is not a recorded day with a mark of its own, at its place before today or from today on. Where the system shows the views as a list for large text, and where VoiceOver speaks the day, it says in words whether such a weekday is still open or was not recorded.
