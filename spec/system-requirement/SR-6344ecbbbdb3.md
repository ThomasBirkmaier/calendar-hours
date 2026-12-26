---
id: 99a4dada-6b65-4213-98d0-6344ecbbbdb3
type: system-requirement
status: draft
title: Show the days behind the remaining on-site days
rationale: Only the days show why a goal is within reach or not.
requirement-type: functional
acceptance-criteria:
  - key: v2t3
    text: Given “Commute” has the calendar role commute, an on-site goal of 60 % and a current month with 8 recorded days, 4 of them attendance days, 2 past weekdays without an event and 10 open days, when the user opens the remaining on-site days, then the app shows each of these 20 weekdays with its kind.
  - key: n398
    text: Given a commute calendar, an on-site goal of 60 %, 3 remaining on-site days in the current month and a past weekday of this month whose only event is the all-day event “Trade fair” in the work calendar, which is no sick title, when the user opens the remaining on-site days, then the app shows this weekday as past and not recorded.
verification-method: test
refines:
  - { id: af2a9c18-772c-44c3-830a-f594f1c191e7, version: n2:581f6866f3f2617f, title: See what a number is made of }
  - { id: 053d369c-adb2-4a83-835e-68e59db545de, version: n2:0df4af5b774b5193, title: Reach a goal for days on site }
based-on:
  - { id: 1aa6fe3c-0ef6-48ea-9ffe-9ba770169753, version: n2:0279699630d1e232, title: What the views contain }
  - { id: c857e139-ddbb-4eb5-9941-1a37d8674f89, version: n2:a5e3093adf418218, title: How the on-site goal works }
  - { id: 5f0262f6-47f7-4ffc-af08-a6aed3f50d45, version: n2:27591947c088bea3, title: Days on site are optional }
---

The system shall show on request for each weekday of a month for which it shows remaining on-site days whether it is an attendance day, another recorded day, an open day or a past weekday that is not a recorded day.
