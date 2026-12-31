---
id: 30d49af0-b5c7-4930-b2f6-61dedd443d7a
type: system-requirement
status: approved
title: Show month and year of the selected week
rationale: "Assumed: A week can lie in two months or years, but the month view and the year view each show only one. On 1 January everybody expects January, as the widget shows it too. In every other week the one with the Thursday holds most of the seven days. Whoever has opened a year or has gone to a month does not want to lose it by the week at its edge."
requirement-type: functional
acceptance-criteria:
  - key: qh9c
    text: Given today is 14 October 2026 and the week from 26 April to 2 May 2027 is selected, when the app shows the month view and the year view, then they show April 2027 and 2027.
  - key: zvvg
    text: Given today is 14 October 2026 and the week from 26 April to 2 May 2027 is selected, when the user goes one week forward, then the month view shows May 2027.
  - key: tq4m
    text: Given today is 14 October 2026 and the week from 29 March to 4 April 2027 is selected, when the app shows the month view, then it shows April 2027.
  - key: xfrb
    text: Given today is Friday, 1 January 2027, when the app is started, then the week view shows the week from 28 December 2026 to 3 January 2027, the month view January 2027 and the year view 2027.
  - key: nrcb
    text: Given today is Wednesday, 30 December 2026, when the app is started, then the week view shows the week from 28 December 2026 to 3 January 2027, the month view December 2026 and the year view 2026.
  - key: zbyt
    text: Given today is 14 October 2026 and the week from 29 December 2025 to 4 January 2026 is selected, when the app shows the month view and the year view, then they show January 2026 and 2026.
  - key: vcpf
    text: Given today is 30 December 2026 and the actual hours of 2027 are open, when the user selects the week from 28 December 2026 to 3 January 2027, then the month view shows January 2027 and the year view 2027.
  - key: xkqx
    text: Given today is 30 November 2026 and the actual hours of November 2026 are open, when the user goes one month forward, then the week from 30 November to 6 December 2026 is selected and the month view shows December 2026.
  - key: qq2v
    text: Given today is 14 October 2026 and the actual hours of September 2026 are open, when the user selects the week from 28 September to 4 October 2026, then the month view shows October 2026 and the actual hours of October 2026 are open.
verification-method: test
refines:
  - { id: a46fcc7d-926b-4390-9326-66cf70020f4e, version: n2:5931289f4a4a564c, title: "A few fixed views: week, month, year" }
based-on:
  - { id: 1aa6fe3c-0ef6-48ea-9ffe-9ba770169753, version: n2:31a09453ce42bd06, title: What the views contain }
status-version: n2:bb25cdc045ac6a7c
---

The system shall show in the month view the month and in the year view the year in which today lies, if the selected week holds today, and otherwise the month and the year in which the Thursday of the selected week lies. As long as a number of a year is open, the system shall instead show this year and its month for each week that holds a day of this year. As long as a number of a month to which the user has gone is open, the system shall instead show this month for the week that is then selected.
