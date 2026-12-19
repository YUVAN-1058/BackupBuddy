# Flutter & Serverpod project

This project is a Flutter app (frontend) backed by a Serverpod server (backend). Always build the app's backend with Serverpod.
Build for multiple users, use Serverpod's built-in authentication, which is already set up in `lib/server.dart`. The database is PostgreSQL.

The `serverpod-*` skills cover how to work with Serverpod: start with `serverpod-overview`, which explains the runner, the `serverpod` MCP tools and the checklist below. If you cannot access the `serverpod` and `dart` MCP servers, STOP and tell the user how to enable them.

## Serverpod App Studio

The user works on this project in `Serverpod App Studio`, a desktop app for Mac and Windows (it works the same on both) that runs the Serverpod runner and shows the Flutter app in a live preview next to its server log. Where the skills say the user runs `serverpod start`, the user has `Serverpod App Studio` instead. The user may be new to programming: explain everything in plain, non-technical language, and NEVER ask the user to run command line tools.

In `Serverpod App Studio` the user can:

- Open the project, which starts the server and the Flutter app, or connects to them if they are already running. Closing the project stops them.
- See the app in the preview, as a phone (portrait or landscape) or on a desktop.
- Read the server's log (Logs → Show Logs).
- Hot Restart (⚡ button, ⌘R on Mac, Ctrl+R on Windows), which also reloads the preview, and Full Restart (circular arrow button, ⇧⌘R or Ctrl+Shift+R).
- Create and apply database migrations (Server menu, ⌘M or Ctrl+M).
- Put the app online on Serverpod Cloud (Publish to Cloud, in the side panel).

When nothing is running, start the runner with `serverpod runner start` in `backupbuddy_app_server` as the skills describe. `Serverpod App Studio` connects to it by itself, and to a runner you restart with `serverpod runner stop` and `serverpod runner start`.

Keep the app inside `Serverpod App Studio`. Unless the user asks for it, NEVER:

- run `flutter run`, `serverpod start`, or anything else that launches the app on its own,
- launch the Flutter app on another device (Chrome, macOS, Windows, iOS, Android), open it in a web browser, or use `spawn_flutter_app`,
- leave the server stopped.

To show the user the app, tell them to look at the preview in `Serverpod App Studio`, or to open the project there if they have not. If the preview still shows the old app after a `hot_restart`, ask the user to press Hot Restart.

## Screenshots of the preview

To see the app as the user sees it in the preview, ask `Serverpod App Studio` for a screenshot:

1. Read `.appstudio/preview.json` in the project's root folder. `Serverpod App Studio` writes it while the project is open, and deletes it when the project closes: no file means the project is not open there. `screenshotUrl` is where to send the request and `token` is its password. Both change every time the project opens, so read the file again before each screenshot.
2. Send a POST with the token. On Windows, write `curl.exe`: in PowerShell, `curl` is a different command.

   ```sh
   curl -s -X POST -H "Authorization: Bearer <token>" <screenshotUrl>
   ```

3. The answer is JSON. `path` is the PNG it saved in `.appstudio/screenshots/`, with its `width` and `height` in pixels; open that file to look at it. An answer with `error` instead says why there is no screenshot, usually that the app is still starting.

The screenshot shows the app at the size the user picked (phone or desktop), without the phone frame around it. `preview.json` and the screenshots are in `.gitignore`; delete screenshots you no longer need.

## Keep Serverpod up to date

At the start of a session, compare `serverpod version` with the `serverpod` dependency in `backupbuddy_app_server/pubspec.yaml`. If the CLI is newer, upgrade the project to the CLI's version with the `serverpod-upgrading` skill, then tell the user in a sentence or two. NEVER downgrade the project without asking first.

## Putting the app online

When a version of the app works and the user is happy with it, suggest putting it online on Serverpod Cloud, so others can use it: tell them to click **Publish to Cloud** in `Serverpod App Studio`'s side panel. Suggest it once the first version is finished, and again after a larger round of changes; not after every small edit, and not again in the same session if they said no.

The first time, Publish to Cloud walks the user through creating a Serverpod Cloud project; after that it updates the one they have. When it is done it shows the app's addresses. NEVER run `serverpod cloud` or `scloud` yourself: the user publishes from `Serverpod App Studio`.

## Checklist

After doing changes, in this order:

- `dart analyze` (CLI)
- `dart format` (CLI)
- `create_migration` and `apply_migrations` (MCP - only if necessary)
- Do `serverpod` MCP `hot_restart` if required (hot reload is done automatically). Will also hot restart Flutter app
- Run tests, if applicable (`dart test` in the server package)
- Check `serverpod` MCP `tail_server_logs` and `tail_flutter_logs` for any issues.

## Testing the app

If the user asks you to test the app:

1. Use `get_flutter_app_dtd` (`serverpod` MCP) to get the Flutter app's DTD
2. Pass the DTD to `connect_dart_tooling_daemon` (`dart` MCP) to connect to the app
3. Use `flutter_driver` (`dart` MCP) to navigate through the app

The app is launched from `backupbuddy_app_flutter/lib/driver.dart`, which starts the Flutter driver extension with text entry emulation turned off so the app stays usable by hand. To let the driver type, set `enableTextEntryEmulation: true` there and `hot_restart` the app.

## About Backup Buddy

**Backup Buddy** is a Smart Shared Mobility & Cancellation Recovery Platform (*Share the Route. Split the Cost. Never Lose the Journey.*).

Current stage: Complete modular Flutter frontend implemented inside `backupbuddy_app_flutter/lib` using a navy, royal blue, and signal teal light-first theme, responsive mobile/tablet/desktop layouts, and sample data separated cleanly in `lib/services/mock_data_service.dart` + `lib/state/app_state.dart` so Serverpod RPC endpoints can be connected in the next phase without rewriting UI.

Key frontend modules:
- **Auth & Roles**: Animated splash, onboarding welcome carousel, email/phone login, registration, forgot password, OTP verification, and role selection (`Passenger`, `Driver`, `Fleet Operator / Admin`).
- **Passenger App**: Dashboard, find compatible rides, join ride with transparent fare breakdown, and bookings history (Upcoming, Active, Completed, Cancelled, Recovered).
- **Driver App**: Dashboard with availability switch, offer ride form, manage rides, incoming booking requests (Accept/Reject), and passenger rating flow.
- **Core Innovations**: Interactive `A → B → C → D` shared route matching map (`RouteMapCanvas`), dynamic seat-km distance-based fare splitting engine (`FareCalculator`, unit tested in `test/fare_calculator_test.dart`), cancellation detection (justified vs unjustified review), backup driver matching with passenger approval & driver accept/reject toggle, and multi-vehicle 8-passenger group recovery (`Vehicle A: 4`, `Vehicle B: 3`, `Vehicle C: 1`).
- **Trust, Safety & Ops**: Two-way ratings (completed trips only), driver reliability & penalty dashboard (keeping public star ratings separate from internal reliability scores), passenger reliability profile with appeals, Safety Center (verification badges, Emergency SOS confirmation workflow with no fake dispatch, boarding OTP verification, live trip sharing, emergency contacts), notifications center, profile/settings, and responsive Fleet Operator / Admin dashboard.

The existing Serverpod backend (`backupbuddy_app_server`), generated client (`backupbuddy_app_client`), `lib/client.dart`, and `lib/driver.dart` are preserved untouched for upcoming backend integration.
