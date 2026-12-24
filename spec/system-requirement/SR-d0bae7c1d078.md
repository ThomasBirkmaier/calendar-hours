---
id: aba5a310-05e4-4243-854c-d0bae7c1d078
type: system-requirement
status: draft
title: Evaluate each day with the weekly target of its time
rationale: A change of the weekly target must not change the evaluation of earlier months afterwards.
requirement-type: functional
acceptance-criteria:
  - key: fsw4
    text: Given 40 h apply from January 2027 and 32 h from March 2027, when the month view of February 2027 with 20 weekdays and no day off is shown, then it shows 160.0 h of target hours.
  - key: mmbr
    text: Given 40 h apply from January 2027 and 32 h from March 2027, when the week of 1 March 2027 without a day off is shown, then it shows 32.0 h of target hours.
  - key: bnq3
    text: Given 40 h apply from January 2027 and 30 h from April 2027, when the week from 29 March to 4 April 2027 without a day off is shown, then it shows 36.0 h of target hours, the sum of three times 8 h and two times 6 h.
  - key: ts0m
    text: Given the earliest weekly target is 40 h from January 2027, when the week from 28 December 2026 to 3 January 2027 without a day off is shown, then it shows 8.0 h of target hours, because a weekly target applies only on the Friday.
  - key: fdcn
    text: Given the earliest weekly target applies from January 2027, when the week from 21 to 27 December 2026 is shown, then it shows no target hours.
verification-method: test
refines:
  - { id: 98e46c89-0e64-44ec-9b0a-36fa9418bfc0, version: n2:3f06780df378560e, title: The weekly target can change }
based-on:
  - { id: 30dc40df-4eee-4611-b77a-1415cee6f29e, version: n2:1a458280b5682018, title: How the weekly target is set }
---

The system shall use for each day the weekly target whose start month is the latest of all start months that are not after the month of that day.
