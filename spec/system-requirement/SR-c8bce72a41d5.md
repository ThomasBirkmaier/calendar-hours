---
id: 437fc9e9-98ec-4d40-8a88-c8bce72a41d5
type: system-requirement
status: approved
title: Only read the calendar
rationale: "Times are maintained in the calendar. Assumed: Write access by the evaluation could corrupt them."
requirement-type: constraint
acceptance-criteria:
  - key: k7ch
    text: Given the source code of the app, when it is inspected for calls that create, change or delete calendar events, then the inspection finds no such call.
verification-method: inspection
refines:
  - { id: de9cab5a-d794-47e5-bbbc-3e4faff24c0f, version: n2:10d9019de9459e95, title: Maintain times only in the calendar }
based-on:
  - { id: 43f73d3f-dc47-4b51-aca5-aa77f865bbb7, version: n2:d824fd67ecd12d41, title: "The calendar is the truth, the statistics only read" }
status-version: n2:a3cfbe03b6ac4cd7
---

The system shall not create, change or delete any event in the device calendar.
