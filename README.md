# Events on the Raqimo intro

The app reads `splash_events.json` from this branch at every start. A change here
reaches every phone with Raqimo 2.2.1 or newer, without a release. Never merge this branch.

```sh
dart run splash_events event ramadan --from 2027-02-08 --until 2027-03-09 --live
dart run splash_events end --live
dart run splash_events status
```

Phones show a change on their next start, a few minutes after the push.
