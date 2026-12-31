---
id: 0e5e8802-7bcc-4178-aafd-6cdc3d68e1c1
type: decision
status: approved
title: No account and no server
rationale: "Assumed: A calendar holds private events, and data that never leave the device cannot be lost elsewhere."
status-version: n2:380c35322e45c392
---

Decided:

- The app needs no account of its own and no server.

Open:

1. Which data leave the device? Assumed: Only the settings, through the Apple Account of the user. Of the calendar they contain the names of the calendars that have, had or were suggested for a calendar role or that are or were left out, the names of their accounts, and the titles that are or were selected, so that another device finds them. A choice that was taken back stays known, because it has to replace the earlier one on the other devices, until the user deletes all settings. Then only the time of the deletion is known.
2. Does the app use software of third parties? Assumed: No, so none can collect data.
3. What applies when no Apple Account is signed in on the device? Assumed: Everything works, and the settings stay on this device.
4. How does the user delete these data? Assumed: With a command in the app, because without the app a Mac keeps them and iCloud can keep them.
5. Does the app show advertising, record how it is used, ask for the location or hand data to artificial intelligence? Assumed: No. It needs none of this to evaluate a calendar.
