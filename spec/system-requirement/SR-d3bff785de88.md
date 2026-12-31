---
id: ce3b4fca-768c-4fef-b278-d3bff785de88
type: system-requirement
status: approved
title: Do without advertising, tracking and location
rationale: "Assumed: A calendar holds private events, and the app needs none of this to evaluate them."
requirement-type: constraint
acceptance-criteria:
  - key: jwb8
    text: Given the source code and the permissions of the app and the widget, when they are inspected, then the inspection finds no advertising, no record of the use, no access to the location and no use of artificial intelligence.
verification-method: inspection
refines:
  - { id: ec9b6873-b309-4cfe-983a-c358feb543d8, version: n2:b34f709c89f64164, title: Use the app without account or server }
based-on:
  - { id: 0e5e8802-7bcc-4178-aafd-6cdc3d68e1c1, version: n2:380c35322e45c392, title: No account and no server }
status-version: n2:118628a501699a0b
---

The system shall show no advertising, record nothing about how it is used, ask for no location and hand no data to artificial intelligence.
