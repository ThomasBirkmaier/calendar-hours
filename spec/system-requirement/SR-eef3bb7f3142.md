---
id: 7bd6d55b-2ee5-459b-9ee9-eef3bb7f3142
type: system-requirement
status: approved
title: Run as an app on the iPhone
rationale: "Assumed: The device calendar on the iPhone holds the events, so the evaluation there needs no further data source."
requirement-type: constraint
acceptance-criteria:
  - key: hhy7
    text: Given an iPhone with iOS 27.0 and granted calendar access, when the app is installed and started and the user gives a calendar the calendar role work, then the week view shows the actual hours from this calendar.
  - key: bwqw
    text: Given an iPhone with the latest released version of iOS and granted calendar access, when the app is installed and started and the user gives a calendar the calendar role work, then the week view shows the actual hours from this calendar.
verification-method: demonstration
refines:
  - { id: 6fa0c002-acad-4fa5-b0ef-77adf8d013bd, version: n2:65cc41c68c3e0653, title: "On iPhone, on Mac and in the widget" }
based-on:
  - { id: bf53fd2b-e520-481a-b91e-42cff101ca6a, version: n2:7e576bc9a03d90f6, title: Native Swift app for iPhone and Mac with a widget }
  - { id: fb951988-9178-4bc3-a95a-ccdbe1670945, version: n2:8d935af479fdcfc2, title: Supported system versions }
status-version: n2:3611dbcb9c231df8
---

The system shall run as an app on an iPhone with iOS 27 or later.
