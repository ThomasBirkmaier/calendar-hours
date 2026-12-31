---
id: 3a5cda14-6efe-4596-882f-bd410cb69cdb
type: system-requirement
status: approved
title: Work without an account
rationale: The user should see numbers right after the first start, without signing in anywhere.
requirement-type: functional
acceptance-criteria:
  - key: m1hm
    text: Given an iPhone or Mac without a signed-in Apple Account and with granted calendar access, when the app is started, then it shows the week view without asking for an account.
  - key: krzc
    text: Given an iPhone or Mac without a signed-in Apple Account, when the user sets an on-site goal of 60 %, quits the app and starts it again, then the on-site goal is still 60 %.
verification-method: test
refines:
  - { id: ec9b6873-b309-4cfe-983a-c358feb543d8, version: n2:b34f709c89f64164, title: Use the app without account or server }
based-on:
  - { id: 0e5e8802-7bcc-4178-aafd-6cdc3d68e1c1, version: n2:380c35322e45c392, title: No account and no server }
status-version: n2:0dcf19324967d1fb
---

The system shall require an account for no function except the transfer of settings to other devices.
