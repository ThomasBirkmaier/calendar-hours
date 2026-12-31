---
id: dc14e5eb-694e-4849-a643-5dabffee0209
type: system-requirement
status: approved
title: Treat events in a commute calendar as commute events
rationale: A commute is no working time, and only the user knows which calendar holds commutes.
requirement-type: functional
acceptance-criteria:
  - key: npkn
    text: Given “Commute” has the calendar role commute and holds “Train” 07:15–08:00 on Monday and the work calendar holds “Project work” 08:00–12:00 on this Monday, when the week view of this week is shown, then it shows 4 h of actual hours.
  - key: w52j
    text: Given “Commute” has the calendar role commute and the work calendar holds “Office commute” 09:00–10:00 on Monday as the only event of the week, when the week view of this week is shown, then it shows 1 h of actual hours and an attendance rate of 0 %.
  - key: f0tn
    text: Given a work event and the all-day event “Office” in a commute calendar on Monday as the only events of the week, when its week view is shown, then it shows an attendance rate of 0 %.
verification-method: test
refines:
  - { id: 86c9aca3-e3ef-4443-9f8f-80fc82bfa823, version: n2:8e65ec5ee6ee3685, title: Separate commute time from working time }
based-on:
  - { id: fc3160f4-1ed7-4e8a-afd3-743ff047f9a6, version: n2:4ade3d2c9c1e6d03, title: How commute time is recognised }
  - { id: 8e2a7db1-aaf6-40af-9225-4a50ba08fa54, version: n2:8db6ac4097e38fbd, title: How calendars are assigned }
supersedes:
  - { id: e1febbc3-74c3-4814-b4eb-bf6a1a07eceb, version: n2:ab1bc1ef32e81de8, title: Select commute titles }
status-version: n2:e429eb3e51aa5f43
---

The system shall treat each timed event in a commute calendar as a commute event, whatever its title.
