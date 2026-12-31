---
id: 64521b83-1785-4e0c-a6db-edf58fbbb0eb
type: system-requirement
status: approved
title: Tell on site and at home by shape
rationale: "Assumed: A colour alone does not tell two things apart for everybody, and the system can tint a widget in one colour."
requirement-type: functional
acceptance-criteria:
  - key: vmx6
    text: Given a week with a commute event on Monday and work events on Tuesday, Thursday and Friday, when the attendance rate of this week is open, then Monday is filled and the other three days are outlined.
  - key: fjck
    text: Given a week with work events from Monday to Friday and commute events on Tuesday and Wednesday, when the large widget shows this week in its list, then Tuesday and Wednesday are filled and the other three days are outlined.
  - key: c6kq
    text: Given a week with 16 h on days on site and 24 h on days at home, when the widget of seven weeks shows this week, then the lower part of its column is darker than the upper one and a gap lies between both.
  - key: qt8f
    text: Given the user has asked the operating system for more contrast and Monday of the current week is a day at home, when the widget of seven weeks is refreshed, then Monday is outlined.
verification-method: test
refines:
  - { id: 0626a311-37b1-48a0-a267-d914c6de9bcc, version: n2:2490e01cfa227e36, title: Evaluate the share of days at home and on site }
based-on:
  - { id: 0dea6518-1d83-4e41-b375-55eb3517994b, version: n2:d344e60f2b30f433, title: How the app looks }
  - { id: 5f0262f6-47f7-4ffc-af08-a6aed3f50d45, version: n2:642704b475a902db, title: Days on site are optional }
status-version: n2:75e2b4f2bec4eaf4
---

As long as at least one calendar has the calendar role commute, the system shall show in the app and in the widgets each day on site as a filled form and each day at home as an outlined one.

The widget of seven weeks shows days at home in another grey in place of an outline, unless the user has asked the operating system for more contrast. In its columns the days at home always stand above the days on site, with a gap between both.
