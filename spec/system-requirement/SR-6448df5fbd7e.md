---
id: 9bd6ee92-3d8c-4d90-ab78-6448df5fbd7e
type: system-requirement
status: approved
title: Select a week on the strip
rationale: The strip shows many weeks at a glance, so any of them is one touch away.
requirement-type: functional
acceptance-criteria:
  - key: cc34
    text: Given the app is open, when the user flicks the strip to the left, then the strip rests on a later week and this week is selected.
  - key: cvy9
    text: Given the app is open, when the user flicks the strip to the right, then the strip rests on an earlier week and this week is selected.
  - key: yqtx
    text: Given the app is open and the strip rests, when the user taps the week beside the cursor on the right, then the next week is selected.
  - key: gm3k
    text: Given the actual hours of a year are open, when the user moves the cursor of the strip with a finger, then it follows the finger and stays inside this year.
verification-method: test
refines:
  - { id: a46fcc7d-926b-4390-9326-66cf70020f4e, version: n2:5931289f4a4a564c, title: "A few fixed views: week, month, year" }
based-on:
  - { id: 0dea6518-1d83-4e41-b375-55eb3517994b, version: n2:d344e60f2b30f433, title: How the app looks }
  - { id: 1aa6fe3c-0ef6-48ea-9ffe-9ba770169753, version: n2:31a09453ce42bd06, title: What the views contain }
status-version: n2:6d6a4ff45672da11
---

The system shall select the week to which the user moves the strip and the week that the user taps on it.
