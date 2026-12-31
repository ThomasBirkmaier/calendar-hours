---
id: 86d94f28-2c82-426e-b12b-a8ccaacbc4eb
type: system-requirement
status: approved
title: Take the role from a missing calendar
rationale: Otherwise a deleted calendar would block the numbers for good.
requirement-type: functional
acceptance-criteria:
  - key: rc7r
    text: Given “Office” and “Side project” have the calendar role work, “Office” is missing in the device calendar and “Side project” holds an event of 2 h in a week, when the user takes the calendar role away from “Office”, then the week view of this week shows 2 h of actual hours.
verification-method: test
refines:
  - { id: 73ee9004-7127-401d-807f-53043e1243db, version: n2:156e49b9e73d621f, title: See the cause instead of a wrong zero }
  - { id: ad3a6c66-5858-42b1-b959-662d0757b02d, version: n2:2ea0aee55b185915, title: Choose my calendars with little effort }
based-on:
  - { id: 8e2a7db1-aaf6-40af-9225-4a50ba08fa54, version: n2:8db6ac4097e38fbd, title: How calendars are assigned }
status-version: n2:a2764cebaa0a1fb8
---

The system shall let the user take the calendar role away from a calendar that is missing on the device.
