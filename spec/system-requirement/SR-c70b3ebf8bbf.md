---
id: 0a6f3677-2517-4a16-ae3d-c70b3ebf8bbf
type: system-requirement
status: approved
title: Suggest a usual first weekly target
rationale: "Assumed: 40 h is the most common weekly target, and a change is mostly known before it applies."
requirement-type: functional
acceptance-criteria:
  - key: yns7
    text: Given no weekly target is set, when the user sets a weekly target, then the app offers 40 h, which the user can change.
  - key: vj4s
    text: Given today is 14 October 2026 and the last weekly target is 36 h from March 2026, when the user adds a weekly target, then the app offers 36 h from November 2026.
  - key: gp9k
    text: Given today is 14 October 2026 and the last weekly target is 36 h from November 2026, when the user adds a weekly target, then the app offers 36 h from December 2026.
verification-method: test
refines:
  - { id: 98e46c89-0e64-44ec-9b0a-36fa9418bfc0, version: n2:848a471158dc8ad2, title: The weekly target can change }
based-on:
  - { id: 30dc40df-4eee-4611-b77a-1415cee6f29e, version: n2:cd70085753d9323e, title: How the weekly target is set }
status-version: n2:8cda446851762340
---

When the user sets the first weekly target, the system shall begin with 40 h. When the user adds another one, the system shall begin with the hours of the last weekly target and with the month after the current one, or with the month after the last start month if this one is later.
