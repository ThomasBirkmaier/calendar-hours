---
id: b239a82c-aeb2-4fd6-9060-daa5cb1830db
type: system-requirement
status: draft
title: Find a chosen calendar on each device
rationale: The same calendar has another identifier on each device, and its account can have another name there.
requirement-type: functional
acceptance-criteria:
  - key: hs11
    text: Given “Office” in the account “Home” has the calendar role work on the iPhone and the Mac holds “Office” in the accounts “Home” and “Club”, when the calendar role has reached the Mac, then only “Office” in “Home” is a work calendar there.
  - key: bnnd
    text: Given “Office” in the account “Home” has the calendar role work on the iPhone and the Mac holds “Office” only in the account “Cloud”, when the calendar role has reached the Mac, then this “Office” is a work calendar there.
  - key: n490
    text: Given “Office” in the account “Home” has the calendar role work on the iPhone and the Mac holds “Office” only in the accounts “Club” and “School”, when the calendar role has reached the Mac, then the app on the Mac names “Office” as missing.
  - key: fj6c
    text: Given “Office” in the account “Home” has the calendar role work and the device also holds “Private” in the account “Home” and “Office” in the account “Club”, when “Office” in “Home” is deleted, then the app names “Office” as missing and “Office” in “Club” is an other calendar.
  - key: pb5f
    text: Given “Office” is the only calendar with this name and has the calendar role work, when it is renamed to “Office 2027” in the Calendar app, then the app names “Office” as missing and “Office 2027” has no calendar role.
verification-method: test
refines:
  - { id: 6fa0c002-acad-4fa5-b0ef-77adf8d013bd, version: n2:65cc41c68c3e0653, title: "On iPhone, on Mac and in the widget" }
based-on:
  - { id: 17aec322-ec68-4d4e-bff1-72390eca0f3d, version: n2:e2cb6b3a4b9673cc, title: How settings are kept in step }
  - { id: 8e2a7db1-aaf6-40af-9225-4a50ba08fa54, version: n2:eee0f98a3e7397e4, title: How calendars are assigned }
---

The system shall apply a calendar role on each device to the calendar with the same name in the same account or, if the device has no calendar in an account of this name, to the only calendar with the same name.
