---
id: dc14e5eb-694e-4849-a643-5dabffee0209
type: system-requirement
status: draft
title: Treat events with a commute title as commute events
rationale: The work calendar contains working time and commute time, and commute time is not working time.
requirement-type: functional
acceptance-criteria:
  - key: npkn
    text: Given “Office commute” is a commute title and the work calendar holds “Office commute” 07:15–08:00 and “Project work” 08:00–12:00 on Monday, when the week view of this week is shown, then it shows 4.0 h of actual hours.
  - key: ssj8
    text: Given “Office commute” is a commute title and the work calendar holds “office commute” 17:00–17:45 on Monday as the only event of the week, when the week view of this week is shown, then it shows 0.0 h of actual hours.
  - key: ffcf
    text: Given “Office commute” is a commute title and the work calendar holds “Office commute planning” 09:00–10:00 on Monday as the only event of the week, when the week view of this week is shown, then it shows 1.0 h of actual hours.
  - key: sx67
    text: Given no title is a commute title and the work calendar holds “Office commute” 07:00–08:00 on Monday as the only event of the week, when the week view of this week is shown, then it shows 1.0 h of actual hours.
verification-method: test
refines:
  - { id: 86c9aca3-e3ef-4443-9f8f-80fc82bfa823, version: n2:969fc15b9438c7bc, title: Separate commute time from working time }
based-on:
  - { id: fc3160f4-1ed7-4e8a-afd3-743ff047f9a6, version: n2:02eb786b660f767b, title: How commute time is recognised }
  - { id: 8e2a7db1-aaf6-40af-9225-4a50ba08fa54, version: n2:634eaa7a8987111d, title: How calendars are assigned }
---

The system shall treat a timed event in the work calendar whose title is a commute title as a commute event instead of a work event.
