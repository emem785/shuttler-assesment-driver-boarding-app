# Driver Boarding App

A Flutter app for shuttle drivers. It shows the trip manifest, boards riders by QR code or typed code, marks no-shows when leaving a stop, and keeps working with no signal. Everything the driver does is saved on the phone first and sent to the server when there is a connection.

- [Running the app](#running-the-app)
- [Running the tests](#running-the-tests)
- [Debug panel](#debug-panel)
- [Architecture](#architecture)
- [From scan to server](#from-scan-to-server)
- [Decisions and trade-offs](#decisions-and-trade-offs)
- [Known limits and what I would do next](#known-limits-and-what-i-would-do-next)
- [One thing I would push back on](#one-thing-i-would-push-back-on)
- [Where AI tools helped](#where-ai-tools-helped)
- [Time spent](#time-spent)

## Running the app

You need Flutter 3.50.3 (Dart 3.14.3), the version CI uses.

```bash
flutter pub get
```

```bash
flutter run
```

Generated code is committed, so you only need this after changing a table, API model, Retrofit interface or route:

```bash
dart run build_runner build
```

### The server is mocked

There is no real backend. When the app makes a request, a sheet opens and asks which response to return. On first launch, keep **Manifest v7** selected and tap **Send Mock Response**. [Choosing the server's reply](#choosing-the-servers-reply) explains the sheet.

### Codes to try

An emulator can type codes. To scan, turn the QR text into a QR code with any generator and use a real device.

| Rider | Typed code | QR text | Result on manifest v7 |
|---|---|---|---|
| Amaka | `K7M2QP` | `SHTL:trp_8F2K:K7M2QP` | Boarded (a second try shows "Already boarded") |
| Bisi | `W8Q4LF` | `SHTL:trp_8F2K:W8Q4LF` | Booking cancelled |
| Another trip | – | `SHTL:trp_OTHER:K7M2QP` | Wrong trip |
| Unknown | `AAAAAA` | `SHTL:trp_8F2K:AAAAAA` | Code not found |

Or scan one of these straight from the screen:

| Tunde (boards) | Ifeoma (boards) | Musa (boards) | Bisi (cancelled) |
|---|---|---|---|
| <img src="qr_samples/tunde.png" width="180" alt="QR code for Tunde"> | <img src="qr_samples/ifeoma.png" width="180" alt="QR code for Ifeoma"> | <img src="qr_samples/musa.png" width="180" alt="QR code for Musa"> | <img src="qr_samples/bisi_cancelled.png" width="180" alt="QR code for Bisi"> |
| `SHTL:trp_8F2K:R4N8WD` | `SHTL:trp_8F2K:H2V6TY` | `SHTL:trp_8F2K:B9X3KE` | `SHTL:trp_8F2K:W8Q4LF` |

## Running the tests

```bash
flutter analyze
```

```bash
flutter test
```

The integration test boards a rider, leaves the stop and waits for the queue to empty. It needs a device or emulator:

```bash
flutter test integration_test
```

`flutter test` fails to load any test if the project's folder path contains an apostrophe, because it breaks Flutter's generated test file. Clone into a path without one.

[CI](.github/workflows/ci.yml) runs the unit and widget tests, then the integration test on an Android emulator, then builds a debug APK. It runs on pull requests and on pushes to `main`.

## Debug panel

There are two sets of debug controls. The **mock API panel** decides what the server replies, and the **debug panel** takes the app offline. Both start from the manifest screen:

![Manifest screen with four numbered controls: the bus icon, the sync status, the mock API button and the Saved on phone count](docs/images/controls.png)

### Choosing the server's reply

The mock API panel comes from the [`mock_api_interceptor`](https://pub.dev/packages/mock_api_interceptor) package. It opens by itself whenever the app makes a request, so to open it, do something that needs the server:

| To get this request | Do this |
|---|---|
| `GET …/manifest` | Open the app, or send it to the background and come back |
| `POST …/events` | Board a rider, or leave a stop with no-shows |

Then tap a reply and tap **Send Mock Response**.

![Mock API panel for a manifest request, with its eight parts numbered and described](docs/images/mock-manifest.png)

The current list also has **Manifest v9**, which is not in this screenshot.

For an events request, the replies cover each outcome the server can return:

![Mock API panel for an events request, describing the accepted, duplicate and rejected replies](docs/images/mock-events.png)

Scroll down for the failures and the preview:

![Lower half of the events panel, describing the 401 and 500 replies and the response preview](docs/images/mock-events-errors.png)

Good to know:

- **A second sheet can follow.** If a reply reports a newer manifest than the phone has, the app asks for the manifest straight away. On v7, both **Accepted** replies do this.
- **Requests can share a sheet.** Use the arrows at the top to pick a reply for each one. The button becomes **Send All**.
- **Answer events within 30 seconds.** After that the app treats the request as timed out and sends it again, so a late reply is ignored.
- **Keep mocking on.** The round button is green when it is on. To change it, tap the button, then tap **ON** or **OFF**. With mocking off, or if you dismiss the sheet, the request goes to a real API that doesn't exist and fails.

The replies are in [`mock_response/`](mock_response/) and are listed in [`mock_registry.json`](mock_response/mock_registry.json).

### Going offline

1. Open the app and load a manifest. The bus icon only appears once there is one.
2. **Long-press the bus icon** at the top left to open the debug panel.
3. Tap the **Connection** switch. The label changes from **Online** to **Offline**.
4. Go back and carry on. Boarding and leaving a stop still work, and **Saved on phone** counts the events waiting.
5. To reconnect, open the panel again and tap the switch. The app sends the waiting events and refreshes the manifest, so the mock API panel opens.

![Debug panel with the back button and the Connection switch numbered and described](docs/images/debug-panel.png)

While the app is offline every request fails as a network error, and the mock API panel doesn't open. The switch is kept in memory, so restarting the app turns the connection back on. A request already in progress when you switch off still finishes.

Use this switch instead of airplane mode. Airplane mode pauses sending events, but manifest requests would still open the mock API panel and get a reply.

### Scenarios to try

Each one assumes a fresh start. Boardings and the cached manifest survive a restart, so uninstall the app or clear its data between scenarios.

**Board offline, then reconnect**

1. Switch the connection off and board Amaka with `K7M2QP`.
2. Tap the pill at the top right of the manifest. The event is waiting in the sync queue.
3. Switch the connection on. The app asks for the manifest and sends the event, so two requests may share the sheet. Choose **Manifest v7** and **Accepted**, and the queue empties. **Accepted** reports version 8, so a second manifest request can follow.

**A booking is cancelled after the phone cached the manifest**

1. Load **Manifest v7**, switch the connection off and board Tunde with `R4N8WD`.
2. Switch the connection on. Choose **Rejected: booking cancelled** for the events request and **Manifest v8** for the manifest.
3. Tunde becomes cancelled and leaves the boarded count. The manifest asks the driver to review it, and the sync queue offers **Acknowledge**.

**A new booking arrives mid-trip**

1. Load **Manifest v7** and board any rider.
2. Choose **Accepted: new manifest (v9)** for the events request. The reply advertises a newer version, so the app fetches the manifest. Choose **Manifest v9**.
3. Obinna (`J4N7PX`) appears at the first stop, and the boarding you made is kept.

## Architecture

The code is split by feature, and each feature has the same three layers.

```
lib/
  app/        app widget and routes
  core/       database, network, dependency injection, navigation, design system
  features/
    manifest/         trip, stops and riders
    boarding/         scanning and typed codes
    stop_departure/   leaving a stop and no-shows
    sync/             sending events, and the sync queue screen
    debug/            debug panel
```

- **Presentation:** pages and widgets, with a Cubit holding the state of each screen.
- **Domain:** entities, rules and repository interfaces. There is no use case layer, because each one would only have called a single repository method.
- **Data:** repositories, local data sources (Drift, on SQLite) and remote data sources (Retrofit, on Dio).

`get_it` wires the pieces together and `auto_route` handles routes. Cubits don't navigate. They emit a state that asks for navigation, and the [navigation module](lib/core/navigation/) turns it into a route change.

**The local database connects everything.** Boarding doesn't know that sync exists: it writes to the database, and sync and the manifest screen both watch the database for changes.

## From scan to server

```mermaid
sequenceDiagram
    actor Driver
    participant Boarding as Boarding feature
    participant DB as Local database
    participant Sync as SyncService
    participant Server

    Driver->>Boarding: Scan QR or type code
    Boarding->>Boarding: Parse code and check trip ID
    Boarding->>DB: Find rider by boarding code
    Boarding->>DB: One transaction: mark boarded and add event to outbox
    Boarding-->>Driver: "Boarded" (no network needed)
    DB-->>Sync: Outbox row added
    Sync->>Sync: Wait 300 ms, check connection
    Sync->>Server: POST events for the trip
    Server-->>Sync: Outcome per event and manifest_version
    Sync->>DB: Remove accepted events, keep rejected ones
    Note over DB,Server: A newer manifest_version makes the manifest screen refetch
```

1. **Parse.** [`BoardingCode`](lib/features/boarding/domain/entities/boarding_code.dart) reads `SHTL:{trip_id}:{boarding_code}`. A QR for another trip is refused straight away. Typed codes have no trip ID, so they go directly to the lookup.
2. **Save.** The rider's status and the outgoing event are [written in one transaction](lib/features/boarding/data/datasources/impl/boarding_local_datasource_impl.dart). A crash can't leave a rider boarded with no event to send, or the reverse. The event gets its `event_id` here.
3. **Confirm.** The driver sees the result without waiting for the network.
4. **Send.** [`SyncService`](lib/features/sync/data/engine/sync_service.dart) groups pending events by trip and sends them oldest first, up to 25 per request. Only one sync round runs at a time.
5. **Settle.** Each event is handled by its own outcome.

A sync round starts when the app opens, returns to the foreground or reconnects, when an event is queued, and when the driver taps to retry.

| Server's answer | What happens to the event |
|---|---|
| `accepted` or `duplicate` | Removed from the queue |
| `rejected` | Kept for the driver to retry or discard |
| `rejected` with `booking_cancelled` | Rider becomes cancelled, and the driver is asked to check with them |
| No result for that event | Stays queued |
| Network error, timeout, 408, 429 or 5xx | Retried up to 10 times with growing delays, then stays queued |
| 401 or 403 | Stays queued without retrying |
| Any other 4xx | Every event in that request is marked rejected |

## Decisions and trade-offs

**The phone is the source of truth during boarding.** A driver at a stop can't wait on a weak connection, so a scan never does. The cost is that the phone can be wrong until it syncs, for example when a booking was cancelled a minute ago.

**Events go through an outbox.** The `event_id` is created once and reused on every attempt, so if a reply is lost, sending again is safe: the server answers `duplicate`.

**The outbox table is the trigger for sync.** Sync watches for new rows, so no feature has to remember to call it.

### Where requirements conflicted

**A fresh manifest against boardings that haven't been sent.** The server's manifest should win, but applying it blindly would erase what the driver just did. So:

- A rider with an unsent event is left alone until the server has answered it.
- Other riders take the server's details, and keep their local boarding progress unless the booking is cancelled.
- If the server rejects the boarding as cancelled, the cancellation wins. The driver is told, because the rider may already be on the bus.

### What the brief left open

- **Batch size:** 25 is my choice, not a server limit. A smaller batch also limits the damage when a whole request is refused.
- **Rejected events:** they stay until the driver acts, because a silently dropped boarding is worse than an extra item on a list. For cancelled bookings the only action is **Acknowledge**, since retrying can't succeed.
- **Late riders:** a no-show can still be boarded. If the no-show event hasn't been sent, the boarding replaces it.
- **Leaving a stop:** everyone who hasn't boarded is ticked as a no-show, and the driver unticks anyone still coming.
- **Update notices:** when a new manifest arrives, a banner says how many riders were added and cancelled, so the list doesn't change without explanation.

## Known limits and what I would do next

In the order I would do them:

1. **Connect a real backend.** There is no base URL or sign-in, the trip ID is fixed to `trp_8F2K`, and the Android release manifest needs the internet permission.
2. **Remove the mock and debug tools from release builds.** They are in every build so that reviewers can use them.
3. **Let drivers undo a wrong boarding.** The API only has `boarded` and `no_show`, so this needs a new event type.
4. **Sync in the background.** Events are only sent while the app is open. Once the retries run out, the next attempt waits for one of the triggers above and not for a timer.
5. **Show other rejections on the manifest.** A rider rejected as `wrong_trip` or `already_boarded_elsewhere` still shows as boarded there. The rejection is only visible in the sync queue.
6. **Bundle the fonts.** They are downloaded on first use, so a first launch with no signal shows the system font.

## One thing I would push back on

**The QR code should not be fixed, readable text.**

`SHTL:trp_8F2K:K7M2QP` never changes and contains nothing that proves who issued it. A rider can send a screenshot to a friend and both can show it. One phone catches the second scan, but two drivers who are both offline will each board someone. The server only answers `already_boarded_elsewhere` after they sync, when both riders may be on the road. At that point the driver has a problem to sort out instead of one that was prevented.

I would have the rider app show a **signed code that expires after a short time**. The driver app could check the signature and expiry offline with a public key, so boarding would still need no signal, and an old screenshot would stop working.

This has costs. The rider app has to refresh the code, keys need rotating, and the check has to allow for phone clocks that are slightly wrong. It also doesn't stop two people sharing a code live within its short window. A rider whose phone has died still needs the typed code, so I would keep it and have the driver confirm the rider's name and seat.

If that is too much for a first release, showing the rider's name and seat for the driver to confirm would be a cheap first step.

## Where AI tools helped

I used Claude Code. It helped most with scaffolding the feature folders, turning the designs into Flutter widgets, refactoring the sync code and writing tests.

**What it got wrong.** The AI-assisted sync design stored a sync status and a rejection reason on every passenger, alongside the outbox. It looked reasonable and the tests passed, but it meant two records of the same fact.

**How I caught it.** While reviewing the sync data source I couldn't see what the status was for, so I asked what used it and whether it was necessary. Almost nothing read it. Tracing the code also showed how the two records could disagree:

1. A rider has two rejected events.
2. The driver retries one and the server accepts it.
3. The rider is marked as synced, although the other event is still rejected.
4. The next manifest refresh overwrites the rider while that rejection is still unresolved.

I had both columns removed. The manifest refresh now asks the outbox directly, and tests cover the two-rejection case and the database upgrade.

## Time spent

About 8 hours, spread over 2 days.
