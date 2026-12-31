---
id: c41a096a-5f20-4e3d-b7b7-44d688ae7def
type: system-requirement
status: approved
title: Keep the settings of a later version
rationale: Devices are not updated at the same moment, and an older version must not undo what the user set in the newer one.
requirement-type: functional
acceptance-criteria:
  - key: dj72
    text: Given a later version on the Mac has stored a setting that the version on the iPhone cannot read and it has reached the iPhone, when the user sets a weekly target on the iPhone, then the setting still applies on the Mac.
  - key: gdt4
    text: Given such a setting has reached the iPhone, when the user deletes all settings there, then the settings on the iPhone do not contain it any more.
verification-method: test
refines:
  - { id: 6fa0c002-acad-4fa5-b0ef-77adf8d013bd, version: n2:65cc41c68c3e0653, title: "On iPhone, on Mac and in the widget" }
based-on:
  - { id: 17aec322-ec68-4d4e-bff1-72390eca0f3d, version: n2:a5f93397399535ff, title: How settings are kept in step }
status-version: n2:4a5d85616d90c507
---

If a later version of the app on another device has stored a setting that this version cannot read, the system shall keep this setting unchanged when it stores and transfers its own settings, until the user deletes all settings.
