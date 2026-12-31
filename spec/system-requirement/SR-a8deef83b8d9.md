---
id: c469377e-7a3e-4b20-9cf9-a8deef83b8d9
type: system-requirement
status: approved
title: Show the hours summary of the month
rationale: "Assumed: Over a month, weeks above and below the target balance out, which no single week shows."
requirement-type: functional
acceptance-criteria:
  - key: cf7k
    text: Given a weekly target of 40 h, no day off and work events of 150 h in total in February 2027, when the month view of February 2027 is shown, then it shows 150 h of actual hours and 160 h of target hours.
  - key: txrj
    text: Given a weekly target of 40 h from January 2027 and no day off, when the month view of January 2027 with its 21 weekdays is shown, then it shows 168 h of target hours.
  - key: q3rt
    text: Given work events of 8 h each on 31 December 2026 and on 1 January 2027 and no other in January 2027, when the month view of January 2027 is shown, then it shows 8 h of actual hours.
  - key: sj5y
    text: Given no weekly target is set, when the month view of December 2026 is shown, then it shows no target hours.
  - key: mmjh
    text: Given a work event from 31 December 2026, 22:00, to 1 January 2027, 02:00, as the only event, when the month view of January 2027 is shown, then it shows 2 h of actual hours.
verification-method: test
refines:
  - { id: a46fcc7d-926b-4390-9326-66cf70020f4e, version: n2:5931289f4a4a564c, title: "A few fixed views: week, month, year" }
based-on:
  - { id: 1aa6fe3c-0ef6-48ea-9ffe-9ba770169753, version: n2:31a09453ce42bd06, title: What the views contain }
  - { id: 30dc40df-4eee-4611-b77a-1415cee6f29e, version: n2:cd70085753d9323e, title: How the weekly target is set }
status-version: n2:05540a1f588be2eb
---

The system shall offer a month view with the hours summary of the selected month.
