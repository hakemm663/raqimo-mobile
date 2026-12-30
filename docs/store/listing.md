# Google Play listing

The store page lives in `android/fastlane/metadata/android/{en-US,ar}`: `title.txt` (30 characters),
`short_description.txt` (80), `full_description.txt` (4000), `changelogs/default.txt` (500) and `images/`
(at most 8 phone pictures, shown in the order of their numbers).

A merge to `main` sends it to Google Play, after the bundle (`release.yml`, job `store-page`). Google then shows
exactly these files: a change made by hand in Play Console is replaced at the next release.
Pictures hold made-up data only.
