# CLAUDE.md: ToolSnap mobile app

Entry point for AI assistants. Everything needed to work here is in this repository.

## What this is

The workers' app of ToolSnap, a system that keeps track of a construction company's tools and vehicles: take, return and hand over a tool
by photo, even without a network. Flutter, Provider, go_router, encrypted SQLite. Checked on Android; the iOS code has never been built.
The API is in `ToolSnap.Server`, the panel in `ToolSnap.AdminReact`. The default branch is `flutter-migration`.

| Question | Where |
|---|---|
| Structure, run, build, tests | `README.md` |
| Phone database, action queue, synchronisation | `docs/offline.md` |
| Sign-in, PIN, keys on the phone | `docs/security.md` |
| What each screen does and for whom | `docs/site/` (published) |
| Process, review, release | `CONTRIBUTING.md` |

## Commands

```bash
flutter pub get --enforce-lockfile
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5029
dart format --output=none --set-exit-if-changed lib test integration_test test_a11y
flutter analyze
flutter test
flutter test test_a11y
flutter gen-l10n                      # after editing lib/l10n/*.arb
dart run tool/update_api_schema.dart  # after an API change
mkdocs serve                          # public documentation, docs/site
```

## Team rules

These are the rules of the whole ToolSnap team, for people and AI assistants alike. `CONTRIBUTING.md` has the full process.

- **Order of work:** issue with yes/no acceptance criteria → short branch `type/topic` → pull request → green CI → squash merge.
  Nobody pushes to the default branch; it is protected.
- **Ready to start:** the goal, the acceptance criteria and the affected parts (server, panel, app) are clear. If not, clarify first
  and do not guess.
- **One change per pull request.** Aim for up to 400 changed lines without generated code. A refactoring, a dependency update, mass
  formatting and a workflow change each go in their own pull request.
- **Conventional Commits** in Ukrainian: `feat: …`, `fix: …`, `docs: …`. The pull request title becomes the commit.
- **Undo with `revert`,** never with `reset` and a force push. A published tag is never moved.
- **Every code change comes with its documentation.** In the same pull request update whatever the change made untrue: `README.md`,
  `docs/`, the public site `docs/site/` with its screenshots, `CHANGELOG.md` (`Unreleased`), these instructions. If nothing needs
  updating, say so in the pull request.
- **Refactoring keeps behaviour:** tests pass before and after without being edited.
- **A test must be able to fail:** run it against the code without your change. Never skip, delete or weaken a test or a CI check to get
  a green result, and never add `continue-on-error`.
- **Secrets** live in environment variables, User Secrets or GitHub Secrets. A secret that reached git is compromised: replace the key,
  deleting the line is not enough. Do not pass secrets or real personal data to AI tools.
- **Only invented data** in tests, screenshots, issues and documentation. No personal files or local machine paths in the repository.
- **Significant decision → ADR** in the server repository (`docs/adr/`): status, context, decision, consequences.
- **Known shortcut → issue** that says what was left out, why, what it costs and when it is to be repaid.
- **Incident:** restore the service first (roll back), then look for the cause, then write a blameless postmortem with owned actions.
- **The person who merges answers for the change,** whoever or whatever wrote it. Read the whole diff; check every function, number and
  claim an AI produced against the code. State plainly what was not verified.

## Rules of this repository

- **Layers:** `ui/<screen>/` (screen and its ViewModel) → `data/repositories/` → `data/services/`, `data/sync/`, `data/local/`. A widget does
  not call HTTP or the database.
- **Expected failures** are returned as `Result` (`lib/utils/result.dart`), not thrown to the screen.
- **Offline first:** an action is written to the queue before any request and has an id made on the phone, so a repeat changes nothing. Do not
  change the format of a queued action without support for actions already waiting on phones.
- **Never delete the phone database** or suggest reinstalling: unsent actions would be lost.
- **Texts:** a key in both `.arb` files, `flutter gen-l10n`, a getter in `lib/config/strings.dart`. Server refusals are translated by code
  (`lib/l10n/error_codes.json`).
- **Secrets on the phone** go only through `secure_storage.dart`. Do not log tokens, PINs, coordinates or photos.
- **Addresses:** `https` for a real server; plain `http` only for `127.0.0.1` and `10.0.2.2`.
- **Tests:** `test/fakes.dart` imitates the server and is checked against `test/api_schema.json`. Do not edit the schema by hand. Tests must
  not need a server, a camera or a network.
- **Appearance:** check light and dark themes, both languages, large text. Buttons need a name for screen readers.
- **Not verified** without a real phone: camera, push, biometrics, geolocation. Say so instead of claiming they work.
- `google-services.json` and signing keys never go to git. There is no release key yet.
