---
id: 09ba9aac-68cf-450e-9915-d8f529bfdd5e
type: system-requirement
status: approved
title: Keep the on-site goal without a commute calendar
rationale: "Assumed: Whoever counts days on site again should not have to set the same on-site goal anew."
requirement-type: functional
acceptance-criteria:
  - key: rvj6
    text: Given “Commute” is the only calendar with the calendar role commute and an on-site goal of 60 % is set, when the user takes its calendar role away and gives it back, then the on-site goal is 60 %.
verification-method: test
refines:
  - { id: c2d2455a-150b-43ad-9f1f-af837fe64252, version: n2:669b48c02e47eb78, title: See days on site only when I use them }
  - { id: 053d369c-adb2-4a83-835e-68e59db545de, version: n2:0df4af5b774b5193, title: Reach a goal for days on site }
based-on:
  - { id: 5f0262f6-47f7-4ffc-af08-a6aed3f50d45, version: n2:642704b475a902db, title: Days on site are optional }
status-version: n2:50a053a981708cb5
---

If no calendar has the calendar role commute any more, the system shall keep the on-site goal that is set.
