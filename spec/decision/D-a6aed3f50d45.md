---
id: 5f0262f6-47f7-4ffc-af08-a6aed3f50d45
type: decision
status: approved
title: Days on site are optional
rationale: For somebody to whom days on site mean nothing, the attendance rate is a field without a use.
status-version: n2:642704b475a902db
---

Decided:

- Days on site are optional. Who does not use them sees no attendance rate, no on-site goal and no difference between days on site and days at home, neither in the app nor in its widgets. The hours get the room.
- For everybody who uses them nothing changes. What the other decisions say about days on site, the attendance rate and the on-site goal applies to these users.

Open:

1. How does the app know whether somebody uses days on site? Assumed: By the commute calendars alone. Somebody uses them as long as at least one calendar has the calendar role commute, also in a week without a commute event, which then has an attendance rate of 0 %. A switch would ask again what the user has already answered with the calendar, and both answers could contradict each other.
2. What does somebody see who chooses a commute calendar only for the time with the commute? Assumed: The attendance rate as well, because a calendar does not say why it was chosen. Whoever wants to see nothing about days on site leaves the calendar role commute empty.
3. What happens to the on-site goal when no calendar has the calendar role commute any more? Assumed: It stays set and counts again as soon as a calendar has this role.
4. How does somebody learn that the app can count days on site? Assumed: From one sentence in the settings, which says that they are not counted and leads to the choice of the commute calendars. It is no question, because nothing is missing.
5. What is open after the last commute calendar has lost its calendar role while an attendance rate was open, for example on another device? Assumed: The hours of the same month or the same year, and in a week nothing, so that the same period stays on show.
