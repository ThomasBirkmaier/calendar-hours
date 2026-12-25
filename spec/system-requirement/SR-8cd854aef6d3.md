---
id: c6b851ba-af56-4a45-9085-8cd854aef6d3
type: system-requirement
status: draft
title: Show the settings in their own window
rationale: "Apps on a Mac have their settings in a window of their own. Assumed: The user wants to see at the numbers what a changed setting does."
requirement-type: functional
acceptance-criteria:
  - key: xs2v
    text: Given the week view of this week is shown on a Mac, when the user opens the settings, then they stand in a second window and the first one still shows the same numbers of the week, the month and the year.
  - key: bg15
    text: Given today is 13 January 2027, a weekly target of 40 h, no day off in this week and the settings open on a Mac, when the user sets 32 h from January 2027, then the window with the views shows 32 h of target hours for this week while the settings are still open.
  - key: fktn
    text: Given the actual hours of a month are open on a Mac, when the user opens the settings and closes them again, then the actual hours of this month are still open.
verification-method: test
refines:
  - { id: 6fa0c002-acad-4fa5-b0ef-77adf8d013bd, version: n2:65cc41c68c3e0653, title: "On iPhone, on Mac and in the widget" }
based-on:
  - { id: c82b21cb-934c-4037-9637-b0fe0d490e6a, version: n2:0c8c3949f8fe42ec, title: What a wide window on a Mac shows }
  - { id: 1aa6fe3c-0ef6-48ea-9ffe-9ba770169753, version: n2:e2f905c894d15c5d, title: What the views contain }
---

On a Mac the system shall show the settings in a window of their own, beside the window with the week view, the month view and the year view.
