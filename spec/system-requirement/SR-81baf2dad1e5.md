---
id: 642c62e1-642f-4712-b21d-81baf2dad1e5
type: system-requirement
status: approved
title: Suggest what the calendars hold
rationale: The user should only have to confirm what is already clear from the names.
requirement-type: functional
acceptance-criteria:
  - key: cbq4
    text: Given no calendar has ever had a calendar role and the device calendar holds “Arbeit”, “Urlaub”, “Deutsche Feiertage” and “Training”, when the app is started, then it suggests work for “Arbeit”, vacation for “Urlaub”, holidays for “Deutsche Feiertage” and nothing for “Training”.
  - key: vy2n
    text: Given no calendar has ever had a calendar role and the device calendar holds “Work”, “Vacation” and “US Holidays”, when the app is started, then it suggests work for “Work”, vacation for “Vacation” and holidays for “US Holidays”.
  - key: fz7t
    text: Given no calendar has ever had a calendar role and the device calendar holds only “Training”, when the app is started, then it suggests no calendar role.
  - key: ry7v
    text: Given no calendar has ever had a calendar role and the device calendar holds “Workouts” and “Work and vacation”, when the app is started, then it suggests nothing for both calendars.
  - key: d5hn
    text: Given “Vacation” is the only calendar with a calendar role, when the user takes this calendar role away, then the app suggests no calendar role.
  - key: gj3v
    text: Given “Vacation” was the only calendar with a calendar role and the user has taken this calendar role away, when the app is started again, then it opens with the week view, suggests no calendar role and asks for the work calendar.
  - key: c1ng
    text: Given no calendar has ever had a calendar role and the device calendar holds “Commute”, “Arbeitsweg” and “Work commute”, when the app is started, then it suggests commute for “Commute” and “Arbeitsweg” and nothing for “Work commute”.
  - key: ypvk
    text: Given no calendar has ever had a calendar role and the device calendar holds “Office” and “Training”, when the app is started, then it suggests work for “Office” and nothing for “Training”.
  - key: qy64
    text: Given no calendar has ever had a calendar role and the device calendar holds “Büro”, when the app is started, then it suggests work for “Büro”.
  - key: vwsy
    text: Given no calendar has ever had a calendar role and the device calendar holds “Work” and “Office”, when the app is started, then it suggests work for “Work” and nothing for “Office”.
  - key: nrwv
    text: Given no calendar has ever had a calendar role and the device calendar holds “Out of office” and “Home office”, when the app is started, then it suggests nothing for both.
  - key: tr4t
    text: Given “Vacation” had a calendar role and the user has deleted all settings, when the app is started again, then it suggests vacation for “Vacation”, which has no calendar role before the user confirms it.
verification-method: test
refines:
  - { id: ad3a6c66-5858-42b1-b959-662d0757b02d, version: n2:2ea0aee55b185915, title: Choose my calendars with little effort }
based-on:
  - { id: 8e2a7db1-aaf6-40af-9225-4a50ba08fa54, version: n2:8db6ac4097e38fbd, title: How calendars are assigned }
supersedes:
  - { id: 0e3ae0e1-e954-4dd3-af2c-295d8f228e62, version: n2:7a9435a6d734318f, title: Suggest commute titles }
status-version: n2:9c0e6c88015e42bf
---

As long as no calendar has ever had a calendar role, or none since the last deletion of all settings, the system shall suggest a calendar role for each calendar whose name contains role words of only this calendar role.
