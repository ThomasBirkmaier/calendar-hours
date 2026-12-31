---
id: c6b851ba-af56-4a45-9085-8cd854aef6d3
type: system-requirement
status: approved
title: Show the settings beside the numbers
rationale: The numbers show what a setting means and what a changed one does. In a window of their own the settings stand apart from what they explain.
requirement-type: functional
acceptance-criteria:
  - key: xs2v
    text: Given the week view of this week is shown on a Mac, when the user opens the settings, then they stand in the same window and it still shows the same numbers of the week, the month and the year.
  - key: bg15
    text: Given today is 13 January 2027, a weekly target of 40 h, no day off in this week and the settings open on a Mac, when the user sets 32 h from January 2027, then the window shows 32 h of target hours for this week while the settings are still open.
  - key: fktn
    text: Given the actual hours of a month are open on a Mac, when the user opens the settings and closes them again, then the actual hours of this month are still open.
  - key: m7qd
    text: Given the settings are open on a Mac, when the user clicks the attendance rate of this month, then the settings ask for the on-site goal, and with a second click they do not any more.
  - key: kwwv
    text: Given the settings are open on a Mac, when the user clicks the actual hours of the week, the month or the year, then the settings ask for the work calendars.
  - key: kz2y
    text: Given the settings are open on a Mac, when the user clicks the attendance rate of the week or the year, then the settings ask for the commute calendars.
  - key: z70z
    text: Given no number is open on an iPhone, when the user opens the settings, then the actual hours of the week, the month and the year still stand above them.
verification-method: test
refines:
  - { id: 946c971b-867d-4781-8477-34ed9767d8f3, version: n2:8d92f2606aec4952, title: Use the app on a Mac like a Mac app }
based-on:
  - { id: c82b21cb-934c-4037-9637-b0fe0d490e6a, version: n2:b11c4aca83bcb97b, title: What a wide window on a Mac shows }
  - { id: 1aa6fe3c-0ef6-48ea-9ffe-9ba770169753, version: n2:31a09453ce42bd06, title: What the views contain }
status-version: n2:761abf07160484c2
---

The system shall show the settings together with the numbers of the week, the month and the year, on a Mac in the same window. On a Mac a click on one of these numbers opens the setting that has the most to do with it.
