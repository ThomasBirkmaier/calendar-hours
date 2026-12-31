---
id: 4905f33e-7db6-442b-83a1-e8d09acc1cc9
type: system-requirement
status: approved
title: Lead to the privacy policy
rationale: App Review Guideline 5.1.1(i) asks for a link within the app.
requirement-type: functional
acceptance-criteria:
  - key: x0qj
    text: Given the settings are open, when the user chooses the privacy policy, then its web page opens in the browser.
  - key: c85z
    text: Given the user has not decided about the calendar access yet, when the app is opened, then it offers the policy.
verification-method: test
refines:
  - { id: 8a364fb2-c384-439c-b080-23fe26c2b54a, version: n2:a090a672e8a9b01b, title: Delete what the app has stored }
based-on:
  - { id: 0e5e8802-7bcc-4178-aafd-6cdc3d68e1c1, version: n2:380c35322e45c392, title: No account and no server }
status-version: n2:0baa0c59cfd9ad38
---

The system shall lead to its privacy policy from the settings and, without calendar access, from the page that says so.
