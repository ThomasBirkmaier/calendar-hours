---
id: 437fc9e9-98ec-4d40-8a88-c8bce72a41d5
type: system-requirement
status: draft
title: Only read the calendar
rationale: "Times are maintained in the calendar. Assumed: Write access by the evaluation could corrupt them."
requirement-type: constraint
acceptance-criteria:
  - key: k7ch
    text: Given the source code of the app, when it is inspected for calls that create, change or delete calendar events, then the inspection finds no such call.
verification-method: inspection
refines:
  - { id: de9cab5a-d794-47e5-bbbc-3e4faff24c0f, version: n2:71f582bcd8f5b340, title: Maintain times only in the calendar }
based-on:
  - { id: 43f73d3f-dc47-4b51-aca5-aa77f865bbb7, version: n2:d44425988b2650c9, title: "The calendar is the truth, the statistics only read" }
---

The system shall not create, change or delete any event in the device calendar.
