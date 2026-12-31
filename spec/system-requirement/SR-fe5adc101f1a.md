---
id: e90984f8-8c98-4584-b0a6-fe5adc101f1a
type: system-requirement
status: approved
title: Select sick titles
rationale: "Sickness can be recognised only by the title. Assumed: The title can be anything."
requirement-type: functional
acceptance-criteria:
  - key: c1dt
    text: Given the work calendar holds the all-day events “Sick” and “Trade fair” and a second all-day event “Sick”, when the user opens the selection, then it offers “Sick” and “Trade fair” once each.
  - key: skm8
    text: Given the work calendar holds “Project work” only as a timed event, when the user opens the selection, then it does not offer “Project work”.
  - key: vf8t
    text: Given “Sick” and “Child sick” are offered, when the user selects both, then both are sick titles.
  - key: f5n9
    text: Given “Sick” is a sick title, when the user clears its selection, then “Sick” is no longer a sick title.
  - key: r9cp
    text: Given the user has not selected anything yet, when the user opens the selection, then no title is a sick title.
  - key: cddt
    text: Given “Sick” is a sick title, when the app is quit and started again, then “Sick” is still a sick title.
  - key: v4v0
    text: Given “Sick” is a sick title and no event in the work calendar has this title, when the user opens the selection, then it offers “Sick” as selected.
  - key: k34s
    text: Given today is 13 January 2027, the current week is selected and the work calendar holds the all-day event “Sick” only in 2023, when the user opens the selection, then it does not offer “Sick”.
verification-method: test
refines:
  - { id: 4b1fa676-2649-4136-968f-7c472f4f7ead, version: n2:eea790b1389633be, title: Vacation and holidays lower the target }
based-on:
  - { id: 62568332-bad7-467f-827b-f0da1184faff, version: n2:6b63b68987102345, title: How days off are recognised }
  - { id: 8e2a7db1-aaf6-40af-9225-4a50ba08fa54, version: n2:8db6ac4097e38fbd, title: How calendars are assigned }
status-version: n2:7eb15c221e2d516f
---

The system shall let the user select the sick titles from the titles of the all-day events in the work calendar and the titles that are already sick titles. At least these are the titles of the last, the current and the next calendar year and those of the year on show.
