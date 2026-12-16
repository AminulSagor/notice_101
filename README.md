# Notice 101

A small notice board on one screen. Students see notices, unread ones stand
out, and tapping a notice opens it in place and marks it read straight away.
If the save fails, the notice goes back to unread and a snackbar offers Retry.

Flutter (stable) · Dart 3 · Riverpod 3 with codegen · go_router · dio ·
freezed · easy_localization (English and Bangla) · light and dark mode.

## How to run

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Generated files (`*.g.dart`, `*.freezed.dart`) are not committed, so run
`build_runner` once after cloning and again after changing an annotated class.

Checks:

```bash
flutter analyze
dart format --set-exit-if-changed lib test
flutter test
```

## Seeing every state

| State | How to see it |
|---|---|
| Loading (skeletons) | Start the app. The mock API answers after **5 seconds** (`loadDelay` in `mock_notice_api_adapter.dart`). |
| Empty | Comment out the marked line `..._db!.values,` in `MockNoticeApiAdapter._getNotices`, or turn on **Answer loads with no notices** in the debug sheet (bug icon in the header) and pull to refresh. |
| Error | Turn off Wi-Fi and mobile data, then start the app or tap Retry. Turn it back on and tap **Retry**. With notices already on screen, **Fail the next load** in the debug sheet only fails the next refresh: the list stays and a "Couldn't refresh" snackbar shows. |
| All caught up | Pick the **Unread** chip and open or mark all notices read. |
| Rollback | Turn on **Fail the next save**, then open an unread notice. It flips to read, then closes and goes back to unread with a "Couldn't mark as read · RETRY" snackbar. |
| Read state after restart | Open a notice, kill the app, start it again. |

Tap the bug icon in the header to open the debug sheet with the fail switches and the language switch (long-pressing the **Notices** title opens it too). It shows in every build, release included, so the error and rollback states can be checked from the release APK.

## Project layout

```
lib/
  main.dart                 wiring: prefs, ProviderScope, EasyLocalization
  app.dart                  MaterialApp.router, themes, locales
  core/
    debug/                  debug switches (fail next load / save, empty)
    localization/           locales, relative time, Bangla digits
    network/                connectivity provider
    router/                 go_router (one route today)
    storage/                SharedPreferences provider
    theme/                  palette, AppSpacing + NoticeColors extensions
  features/notices/
    domain/                 Notice, NoticeCategory, NoticeException,
                            NoticeRepository contract + provider
    data/                   DTOs, Dio mock adapter, remote + local sources,
                            NoticeRepositoryImpl, data providers
    presentation/           controllers (notices, filter, expanded card),
                            screen, widgets
assets/
  mock/notices.json         12 notices, English and Bangla
  translations/en.json, bn.json
```

## Mock API

A Dio `HttpClientAdapter` answers every request from `assets/mock/notices.json`.
No request leaves the device and there are no API keys.

| Call | Returns |
|---|---|
| `GET /notices` | 200 `{ server_time, notices: [...] }` |
| `GET /notices?filter=unread` | 200, same shape, only `is_read: false` |
| `POST /notices/{id}/read` | 200 `{ id, is_read: true }` |
| `POST /notices/{id}/unread` | 200 `{ id, is_read: false }` (added for swipe to unread) |
| `POST /notices/read-all` | 200 `{ updated: <count> }` |
| `POST /debug/reset` | reloads the JSON file (debug sheet only) |

Read flags live in memory inside the adapter, so after a save the next `GET`
returns the new state. They are also saved in `SharedPreferences`, so they
survive a restart.

## Key decisions

- **Screens never import the data layer.** `NoticeRepository` and its
  provider live in `domain/`. The provider throws until `main.dart` overrides
  it with `NoticeRepositoryImpl`, the only place the two layers meet.
- **Optimistic updates in the controller.** `NoticesController` flips the
  read flag in state first, then saves. On failure it flips the same ids back
  and returns `SaveResult.rolledBack`, which the UI turns into a snackbar with
  Retry. The unread count is derived from the list, so it counts down at once.
- **Double tap guard.** A `Set` of ids with a save in flight; a second tap on
  the same notice is skipped. Mark all read has its own flag, and its button
  is disabled once nothing is unread.
- **No raw errors.** The repository turns every Dio or parsing error into a
  `NoticeException`. The UI only shows translated, friendly text.
- **Riverpod retry is off** (`ProviderScope(retry: ...)`). Riverpod 3 retries
  failed providers by default, which would hide the error state.
- **Taps are guarded twice.** A quick double tap on a card does not open
  and close it again (350 ms window), and no notice is saved twice.
- **Pull to refresh everywhere.** The list, the empty views and the error
  view can all be pulled down; on the error view it works like Retry.
- **Pull to refresh keeps the list.** A failed refresh keeps what is on screen
  and shows a snackbar instead of replacing the list with the error view.
- **Unread is obvious without colour.** Unread cards carry the word "New";
  read cards fade back (opacity from the theme). The Unread chip carries the
  unread count badge, which counts down the moment a notice is opened.
  Screen readers hear "Unread" or "Read" first.
- **The open notice stays put in the Unread view.** Opening a notice marks it
  read, but it stays on screen until it is closed or the chip changes, so it
  does not vanish while being read.
- **Saved read flags win over the server.** After a restart the mock API
  starts from the JSON file again, so the device copy decides.
- **Believable times.** The JSON is written around `anchor_time`; the adapter
  shifts all dates so the anchor is "now", so labels read "2 h ago" or
  "Yesterday" whenever the app runs. The sample brief used time-only values
  (`"09:45:00"`); full ISO dates were needed to show days.
- **Theme only.** Colours come from `ColorScheme` plus a `NoticeColors`
  extension, spacing from an `AppSpacing` extension. Palette from the brief:
  `#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`.
- **Offline check.** The mock adapter asks `connectivity_plus` before
  answering, so turning off the network shows the real error state.
- **Delays.** Loads wait 5 seconds (as asked, to make skeletons easy to
  check). Saves wait 0.8 seconds so the rollback is visible but not slow.

## Bonus done

- Category chips (Exams, Classes); General notices show under All.
- Swipe a card either way to mark read or unread, with Undo.
- Attachment chip when a notice has a link (tap copies the link).

## What I cut

- Opening attachment links in a browser (would need `url_launcher`); the chip
  copies the link instead.
- Widget and golden tests; there are unit tests for the controller only.
- Manual light/dark and language settings screen: theme follows the system,
  language switches from the options sheet (long-press the title), so the
  header stays exactly as in the design.

## With more time

- Widget tests for each state and golden tests in both themes and languages.
- Queue saves made offline and send them when back online.
- Real pagination and server-driven unread counts.
- Bundle a Bangla font (e.g. Noto Sans Bengali) for consistent rendering.
- CI running analyze, format and tests on every push.

## Screenshots and recording

All on one phone. Files are in [`docs/screenshots/`](docs/screenshots/).

| Notices | Notice opened | Save failed (rollback) | Loading |
| --- | --- | --- | --- |
| <img src="docs/screenshots/01_notices.jpg" width="200"> | <img src="docs/screenshots/02_notice_opened.jpg" width="200"> | <img src="docs/screenshots/03_save_failed.jpg" width="200"> | <img src="docs/screenshots/04_loading.jpg" width="200"> |

| Empty | Error (dark, Bangla) | All caught up | Dark mode, Bangla |
| --- | --- | --- | --- |
| <img src="docs/screenshots/05_empty.jpg" width="200"> | <img src="docs/screenshots/06_error.jpg" width="200"> | <img src="docs/screenshots/07_caught_up.jpg" width="200"> | <img src="docs/screenshots/08_dark_bangla.jpg" width="200"> |

Screen recording (30 seconds): [watch on Google Drive](https://drive.google.com/file/d/1jt_zN9QsFz2otgC0OtVsh_wTWHSvVUig/view?usp=sharing)

## AI usage log

AI tools were used. Every prompt, one by one, is in
[`docs/AI_PROMPTS.md`](docs/AI_PROMPTS.md).
