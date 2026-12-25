# Ways of the strip

How the strip moves on its own, and what the app has to tell `Screen` for it. How it looks stands in
[Strip](design/strip.md), [Settings](design/settings.md) and [Home](design/home.md).

## Each week holds the cursor

The strip has a place, which a hand moves evenly, and is seen a little beside it. `Dial` goes from one to
the other and back. `Screen.pose(at:)` and all that follows from it is what is seen; `Motion` has the place.

- The faster the strip goes on its own, the less a week holds it, otherwise the weeks would shake. That
  counts for its own ways and for the momentum after a flick.
- Under a hand the strip has no speed of its own, so each week holds it as much as at rest, however fast the
  hand is. That counts for a finger on the strip, a swipe above it, a trackpad and a wheel. So nothing moves
  under a finger that rests, and nothing goes against one that slows down.
- Whoever takes hold of the strip or lets it go leaves it where it is seen.

## Three ways without a hand

`Journey` says which one the strip is on. The figures then do not follow the cursor, see
[Rules that keep the figures true](architecture.md#rules-that-keep-the-figures-true).

| Way | What the app does | What the screen does |
| --- | --- | --- |
| start | gives the first `StripPicture` to `fit(_:at:)` with the moment of now | the strip glides in, and the line of the week fills |
| first start | calls `openSettingsAtFirstStart` before that, and lets the first picture come out of one without weeks by `replacing(_:on:)` | the columns grow from their line, and nothing glides |
| a change of a setting | calls `show(_:in:_:at:)` once, with the settings and the facts from before | the strip goes to the week of the first day that has another target or another attendance after the change, stays there and goes home |
| the settings close | takes the step | the strip goes to the present week |

- The way home is planned together with the way to the week, so nothing has to wake the screen for it.
- The strip sets out from where it is seen, also from another year. The years change places while nobody
  sees one, and the way home leads to the present one.
- The figures take the month and the year of the Thursday of that week, as they do under a hand.
- A change that belongs to no week is seen in place. If the strip is on its way to a week or stays there,
  all that is known is seen at once and the strip goes home.
- A change that comes while a hand holds the strip is only seen in place, and so is each one with Reduce
  Motion and with a text so large that the screen is a list. Who asks for less motion on the way finds
  everything where it belongs with the next step.
- The line of the week shows the week that the figures tell of, and not those that the strip passes.
- A hand on the strip ends each way at once, and all that is known is seen at once. The figures then follow
  the cursor, and the line of the week goes evenly to the week there.
- `Pose.filling` says how much of the line of the week is there. No picture of this line uses it yet, see
  [Not in the package yet](design.md#not-in-the-package-yet).

## A new reading

It never replaces the columns at once.

1. `StripPicture(…).replacing(last, on: screen.scale(at: now))` takes over the columns that are seen.
2. `screen.fit(picture, at: now)` lets them go evenly to the new ones, and the blocks of one calendar with
   them. On the way to a changed week they set out when the strip arrives there. Columns that are on their way from the change before go on to
   its end meanwhile, because the figures already tell of it.
3. While `screen.tellsOfLastFacts(at: now)` is true, `HomePage` is made of the `Facts` that were on show when
   the strip set out: of their reading and their settings, with the `Moment` of now. As soon as it is false,
   the app takes over the newest ones, so all figures turn in one frame. `ShownSettings` are always the
   newest ones, because a control has its new value at once. The strip needs nothing for this: its picture still
   writes the figures of the last one below the months, and they turn in the same frame.

A second change on the way does not replace what is on show: nobody has seen the first one yet, and both
are seen when the strip arrives. So the app takes over the newest facts, if it may, also just before each
`show`. `LastFactsTests` does all of this.
