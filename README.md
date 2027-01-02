<h1>
  <picture><source media="(prefers-color-scheme: dark)" srcset="site/icons/icon-dark.svg"><img src="site/icons/icon-light.svg" width="34" height="34" alt="" align="top"></picture>
  Calendar Hours
</h1>

<p>
  <picture>
    <source media="(max-width: 600px) and (prefers-reduced-motion: reduce) and (prefers-color-scheme: dark)" srcset="docs/readme/week-narrow-dark-still.webp">
    <source media="(max-width: 600px) and (prefers-reduced-motion: reduce)" srcset="docs/readme/week-narrow-light-still.webp">
    <source media="(max-width: 600px) and (prefers-color-scheme: dark)" srcset="docs/readme/week-narrow-dark.webp">
    <source media="(max-width: 600px)" srcset="docs/readme/week-narrow-light.webp">
    <source media="(prefers-reduced-motion: reduce) and (prefers-color-scheme: dark)" srcset="docs/readme/week-wide-dark-still.webp">
    <source media="(prefers-reduced-motion: reduce)" srcset="docs/readme/week-wide-light-still.webp">
    <source media="(prefers-color-scheme: dark)" srcset="docs/readme/week-wide-dark.webp">
    <img src="docs/readme/week-wide-light.webp" width="100%" alt="Your working hours, read from your calendar. A glass runs over a calendar week from Monday to Friday. Each day that it has read lies down in the app, until the week shows 37.5 of 36 hours and 60% on site.">
  </picture>
</p>

See week, month and year against your weekly target, and your share of days on site. Free, for iPhone and Mac.

**[Homepage](https://thomasbirkmaier.github.io/calendar-hours/)** &nbsp;·&nbsp; [Privacy](https://thomasbirkmaier.github.io/calendar-hours/privacy.html) &nbsp;·&nbsp; [Build it](#build-it) &nbsp;·&nbsp; [Look inside](#look-inside) &nbsp;·&nbsp; [License](#license)

**[Download on the App Store](https://apps.apple.com/app/id6851829435)**, for iOS 27 or later. The Mac app follows soon.

## See what a number is made of

<p>
  <picture>
    <source media="(max-width: 600px) and (prefers-color-scheme: dark)" srcset="docs/readme/numbers-narrow-dark.webp">
    <source media="(max-width: 600px)" srcset="docs/readme/numbers-narrow-light.webp">
    <source media="(prefers-color-scheme: dark)" srcset="docs/readme/numbers-wide-dark.webp">
    <img src="docs/readme/numbers-wide-light.webp" width="100%" alt="The app four times, each with another number open. Week: each day with its events and hours. On site: the days on site, days off included. Month: its weeks, and in red the target today. Year: every week, and hours by month.">
  </picture>
</p>

## You keep your calendar. The app counts.

- **Hours** are what the events of your work calendar cover. A gap is a break, and what is planned counts too.
- **The target** is yours for each week, and can change with any month. A day off lowers it by a fifth.
- **On site** is a day with a commute in your calendar, and a day off counts as one. It is up to you: without a calendar for commutes, the app leaves it out.
- **Other calendars** have their hours as well, without a target.

## The app only reads

It changes nothing in your calendar. No account, no location, no server, no tracking, no AI, no third-party code. Only its settings leave your device, to your own iCloud.

The code is held to that: [the gate](docs/development.md#the-gate) refuses a change that writes to a calendar or opens a connection.

## Build it

On a Mac with Xcode 27.3:

```sh
git clone https://github.com/ThomasBirkmaier/calendar-hours.git
cd calendar-hours
open App/CalendarHours.xcodeproj
```

Run the scheme `CalendarHours` in a simulator. For your own iPhone or Mac, first [set your team and your identifiers](docs/development.md#on-a-device-of-your-own). To change something, `tools/install.sh` gets the tools and `tools/gate.sh` runs all checks.

## Look inside

- **[Architecture](docs/architecture.md)**: four Swift packages, and how an event becomes a figure
- **[Design](docs/design.md)**: one screen, true greys, hairlines, and one red that means “now”
- **[Requirements](spec)**: every rule with its need and the criteria that the tests name, kept with [ReqSeq](https://github.com/ThomasBirkmaier/ReqSeq)
- **[Development](docs/development.md)**: the gate, the tests, the homepage, the release

## License

[Apache License 2.0](LICENSE): fork it, change it, build on it. Only the name and the icon are [not included](NOTICE).

A bug or a question is welcome as an [issue](https://github.com/ThomasBirkmaier/calendar-hours/issues), a security problem [in private](SECURITY.md). Only the owner changes this repository, so your own changes belong in your fork.
