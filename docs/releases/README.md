# Release notes

One file for each version tells in simple words what people notice: `1.0.md`, or `1.0-beta.1.md` for a
version before it. `tools/release-notes.sh` puts it on top of the release and folds below it every change
on the main branch since the release before, from the first lines of the commits. So nobody keeps a list.

- One bold line says what the release is about.
- Three to five points follow, each a bold word and one or two sentences on what a person can do now.
- They use the words of the app and name no code, no requirement and no pull request.
- Whoever has to do something after the update reads it here, in a point of its own.
- The last lines say where to get the app, and for which systems it is.

## Publish a release

1. Set `MARKETING_VERSION` in `App/Config/Project.xcconfig` and write the file here, in one pull request.
2. Start the workflow `Release` on the main branch. It shows the whole text and publishes nothing.
3. Read the text, then start it once more to publish. This sets the tag, too, on the newest state.

```sh
tools/release-notes.sh 1.0                                      # the text, on your own machine
gh workflow run release.yml -f version=1.0                      # the text, in the summary of the run
gh workflow run release.yml -f version=1.0 -f publish=true      # the release
```

A tag that is out never moves and its name is used up, even after somebody deletes the release. Only the
title and the text can still change. The app itself goes another way, see
[Release](../development.md#release).
