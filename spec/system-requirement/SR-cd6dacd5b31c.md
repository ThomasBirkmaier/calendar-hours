---
id: 74f8dcfe-3ba2-4f3d-8ed5-cd6dacd5b31c
type: system-requirement
status: approved
title: Tell that an update of the app is needed
rationale: A setting without effect can make the numbers wrong, for example a calendar role that only the later version knows.
requirement-type: functional
acceptance-criteria:
  - key: ztmt
    text: Given a later version on the Mac has stored a setting that the version on the iPhone cannot read and it has reached the iPhone, when the user opens the app on the iPhone, then it shows that an update of the app is needed.
  - key: qg5f
    text: Given an earlier version has stored a commute title, when the app is started, then it does not show that an update of the app is needed.
verification-method: test
refines:
  - { id: 6fa0c002-acad-4fa5-b0ef-77adf8d013bd, version: n2:65cc41c68c3e0653, title: "On iPhone, on Mac and in the widget" }
based-on:
  - { id: 17aec322-ec68-4d4e-bff1-72390eca0f3d, version: n2:a5f93397399535ff, title: How settings are kept in step }
status-version: n2:49a74d6ba564f42f
---

If a later version of the app on another device has stored a setting that this version cannot read, the system shall show that an update of the app is needed.
