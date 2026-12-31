---
id: b239a82c-aeb2-4fd6-9060-daa5cb1830db
type: system-requirement
status: approved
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
  - key: h7vr
    text: Given the iPhone holds a calendar as “Office” in the account “Home”, the Mac holds the same calendar as “Office” in the account “Cloud” and the user has given it the calendar role work on both before the two were connected, when both are connected, then it is a work calendar on both and neither names a calendar as missing.
  - key: swnb
    text: Given the iPhone holds a calendar as “Office” in the account “Home”, the Mac holds the same calendar as “Office” in the account “Cloud” and it has the calendar role work on both, when the user takes the calendar role away on the Mac, then it has no calendar role on the iPhone either.
  - key: cpyd
    text: Given “Garden” in the account “Home” is left out on the iPhone and the Mac holds “Garden” only in the account “Cloud”, when the choice has reached the Mac, then this “Garden” is a left-out calendar there.
  - key: x05f
    text: Given the iPhone holds “Calendar” in the accounts “Home” and “Club”, the Mac holds it only in “Club” and the one in “Home” is left out on the iPhone, when the user gives “Calendar” the calendar role work on the Mac and it has reached the iPhone, then only “Calendar” in “Club” is a work calendar on the iPhone.
  - key: rx77
    text: Given the iPhone holds “Calendar” in the accounts “Home” and “Club”, the Mac holds it only in “Club” and the user has shown it again on the Mac after the one in “Home” was left out on the iPhone, when the user leaves out the one in “Home” on the iPhone again and iCloud has delivered the change, then “Calendar” in “Club” is an other calendar on both.
  - key: k8xt
    text: Given the device holds two calendars “Office” in the account “Home”, when the user gives one of them the calendar role work, then both are work calendars and the app names none as missing.
  - key: c7wv
    text: Given “Office” in the account “Home” has the calendar role work on the iPhone and the Mac holds “Office” only in the accounts “Club” and “School”, when the user gives the one in “Club” the calendar role work on the Mac, then the app on the Mac names no calendar as missing.
  - key: q3s1
    text: Given the iPhone holds “Calendar” in the accounts “Home” and “Club”, the Mac holds it only in “Club” and the user has taken the calendar role away from the one in “Home” on the iPhone, when the user gives “Calendar” the calendar role work on the Mac and iCloud has delivered it, then only “Calendar” in “Club” is a work calendar on the iPhone.
verification-method: test
refines:
  - { id: 6fa0c002-acad-4fa5-b0ef-77adf8d013bd, version: n2:65cc41c68c3e0653, title: "On iPhone, on Mac and in the widget" }
based-on:
  - { id: 17aec322-ec68-4d4e-bff1-72390eca0f3d, version: n2:a5f93397399535ff, title: How settings are kept in step }
  - { id: 8e2a7db1-aaf6-40af-9225-4a50ba08fa54, version: n2:8db6ac4097e38fbd, title: How calendars are assigned }
status-version: n2:2881d2ae1530756d
---

The system shall apply a calendar role and the choice to leave a calendar out on each device to the calendar with the same name in the same account or, if the device has no calendar in an account of this name, to the only calendar with the same name. Two calendars with the same name in the same account are one calendar for this. A choice to leave out or to show a calendar that was made under its own account comes before one made under another.
