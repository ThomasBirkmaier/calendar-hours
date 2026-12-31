---
id: fd324e97-4ed1-4165-94ad-ff241bc3f75d
type: system-requirement
status: approved
title: Keep settings that are not readable
rationale: "Assumed: Damaged settings may still be of use for a repair, and a new choice must not destroy them."
requirement-type: functional
acceptance-criteria:
  - key: fh0g
    text: Given the settings on the device are damaged, when the user sets an on-site goal of 60 %, then the goal applies and the damaged settings are still on the device.
  - key: hxg2
    text: Given the settings in the Apple Account are not readable, when the user sets an on-site goal of 60 %, then the goal reaches the Apple Account and what was not readable is still there.
verification-method: test
refines:
  - { id: ad3a6c66-5858-42b1-b959-662d0757b02d, version: n2:2ea0aee55b185915, title: Choose my calendars with little effort }
based-on:
  - { id: 17aec322-ec68-4d4e-bff1-72390eca0f3d, version: n2:a5f93397399535ff, title: How settings are kept in step }
status-version: n2:548df859ef5117d8
---

If the system cannot read the stored settings, it shall keep them under another name on the device or in the Apple Account before it stores a new choice in their place.
