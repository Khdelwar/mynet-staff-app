# MyNet staff app

Flutter app (Android + iPhone) for MyNet ISP staff. All data comes from
[mynet-erp](https://github.com/Khdelwar/mynet-erp) over its staff API
(`{ERP_BASE_URL}/api/staff/v1`, see `docs/STAFF_APP_API.md` in mynet-erp).

- **App name:** MyNet Staff · **App id:** `net.mynet.staff` (Android and iOS)
- **Languages:** Bangla (default) and English
- **Sign-in:** ERP email or mobile, plus the 2FA code when the user has
  2FA on. The user's role needs "Staff app" (`staff_app.use`).

## Screens

Phase 14. This app is STF-10. The staff API sections are STF-01 … STF-10
in mynet-erp `docs/STAFF_APP_API.md`.

| Screen | What it does | ERP endpoints |
| --- | --- | --- |
| Login | Email or mobile (`identifier`), password, install `device_id`, phone model, app version. 2FA sends `challenge_token` and `challenge` | `POST /auth/login`, `POST /auth/two-factor` |
| **The ERP itself** (STF-16) | After sign-in the app shows the ERP's own pages in a web view, signed in as this user with their own permissions. Under it a slim bar: back, home, duty, job offers (technicians), app settings. Files, uploads, calls, maps, copy, code scan, pull to refresh and confirm boxes are handed to the phone. A tapped notification opens its ERP page (a job offer: the app's own) | `POST /web-session` |
| Header and menu | As the ERP on a phone: menu, title, quick add (`clients.create`), bell with what waits for this login, language, profile, and the client search under it (`clients.view`). The charcoal menu has the ERP's sections and only the pages this login may open | `GET /me`, `GET /pending`, `GET /clients/suggest` |
| Home | With `dashboard.view` the ERP dashboard: solid cards, this month's chart, what needs a look, clients by status, figures. Everyone else: greeting, wallet and their own pages | `GET /me`, `GET /dashboard` |
| Tickets | Own tickets (or everyone's, when the ERP allows it), status, notes with photos, house GPS, live dBm | `GET /tickets`, `POST /tickets/{id}/status`, `POST /tickets/{id}/comments`, `POST /clients/{id}/location`, `POST /clients/{id}/dbm` |
| Account (from the header's profile) | Email, mobile, language, app lock, My phones, sign out | `GET /devices`, `DELETE /devices/{id}`, `POST /auth/logout` |
| Duty | Start and end duty. The bar's button shows whether it is on, or that the phone gives no location. While it is on, the phone sends location at the ERP's interval whatever page is open, also with the screen off, and shows "MyNet: location on" (`lib/state/duty_controller.dart`) | `GET /duty`, `POST /duty/start`, `POST /duty/end`, `POST /locations` |
| Job offers | Accept or reject a ticket offered to this technician (`tickets.update`) | `GET /offers`, `POST /offers/{id}/accept`, `POST /offers/{id}/reject` |
| Assign | Nearest technicians, assign, or start an offer (`tickets.assign`) | `GET /tickets/{id}/suggestions`, `POST /tickets/{id}/assign`, `POST /tickets/{id}/offer` |
| Push | After sign-in, and when Firebase refreshes the token, this phone is registered. Sign-out unregisters, then logs out. A tap opens the ticket (`ticket_assigned`, `ticket_helper`, `ticket_unassigned`), the offer (`ticket_offer`), or the chat (`support_chat`) | `POST /push/register`, `POST /push/unregister` |
| Materials / Install | Parts used on a ticket and scanned items (one `request_key` per save); a new line's ONU SN/MAC, POP, router | `/tickets/{id}/materials`, `/tickets/{id}/scan`, `/tickets/{id}/install` |
| Sell products | Scan or type a code, price, cash / due / digital (with its TrxID), a client or "new connection" (client ID later) | `GET /sales`, `POST /sales/scan`, `POST /sales`, `POST /sales/{id}/client` |
| Expense receipt | The expense dialog takes a receipt photo (multipart `receipt`) | `POST /collection/expenses` |
| Wallet / Expiring / Recharge | Reseller wallet and transactions, own clients running out, recharge after the ERP's quote (TrxID for bKash / Nagad /…) | `/reseller/wallet`, `/reseller/expiring`, `/clients/{id}/recharge-quote`, `/clients/{id}/recharge` |
| HR | Own attendance, ask / cancel leave and advance | `/hr/me`, `/hr/leaves`, `/hr/advances` |
| My payslips | Own payslips (approved / locked months): earnings, deductions, net, days; the same PDF as the web, shared from the phone | `GET /hr/payslips`, `GET /hr/payslips/{id}/pdf` |
| Approvals | Handovers sent to you (approve all or part, reject with why) and others' expenses with the receipt photo (approve / reject) | `GET /collection/approvals`, `POST /collection/handovers/{id}/approve|reject`, `POST /collection/expenses/{id}/approve|reject` |
| Client work | On the client page, each only when the ERP allows it: change package (the cost first), discount, note, SMS, history | `GET /clients/{id}/packages`, `/package-quote`, `/history`; `POST /clients/{id}/package`, `/discount`, `/notes`, `/sms` |
| Wallet | On the home page and in the menu: own balance (cash in hand + fund) and its latest lines; with `wallets.view` the staff total and everyone's wallet | `GET /wallet`, `GET /wallets`, `GET /wallets/{user}` |
| Fund request / send | Ask one person for money or send it; they accept all or part, or reject. An owner chooses the ledger. A push (`fund_request`) opens it | `GET /fund-requests`, `POST /fund-requests`, `POST /fund-requests/{id}/accept`, `/reject`, `/cancel` |
| New client / contact / new ticket | Quick add (PPPoE, package, optional POP / router), fix phone / address / NID, open a ticket and go to the nearest technicians | `GET /clients/form-options`, `POST /clients`, `PATCH /clients/{id}/contact`, `GET /tickets/options`, `POST /tickets` |
| Near me with due | From the collect screen: clients with a due near the phone, nearest first | `GET /collection/clients?lat&lng&due_only=1` |
| Code scan / receipt share | Camera reads ONU / item / part codes (ticket scan, sales, install ONU SN); the payment receipt is shared as a picture (no printer) | (same endpoints) |

`android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist` are in git for app id `net.mynet.staff` (Firebase project `mynet-7e283`). The Android file also lists the customer app package. Push stays off if Firebase refuses the token.

The menu draws only the screens `GET /me` lists for this login.

The ERP's pages (STF-16): `lib/ui/erp_web_screen.dart` is the web view and the
bar, `lib/web/erp_links.dart` decides what each address does (page, sign-in,
file, another app, nothing) and `lib/web/page_script.dart` runs in the page. The
sign-in code goes only to the ERP the app is signed in to, in a header. An ERP
without `POST /web-session` answers 404 and the app draws its own pages, the
ones listed below the first row.

The look is the ERP's (STF-15): `lib/ui/erp_shell.dart` is the frame of every
menu page, `lib/ui/features.dart` the menu, `lib/ui/theme.dart` the colours.
The ERP has no dark theme, so the app has none. With an ERP from before STF-15
the chart, the bell's number and the client tab counts are simply missing.

## Security

- Token in the phone's Keystore / Keychain; never in plain storage or logs.
- The ERP signs the phone out at once when the user is turned inactive, loses
  "Staff app", or the password changes (lost phone: change the password).
- Optional app lock (fingerprint / face / screen lock) after a minute away.
- https only; Android backup is off.

## Run

```bash
flutter pub get
```

```bash
flutter run --dart-define=ERP_BASE_URL=https://your-erp-host
```

One app serves every ISP that runs the ERP: on the login screen staff type
their ERP address (e.g. `bill.example.com`, https only). It is saved after the
first successful sign-in and shown with a "Change" button. `ERP_BASE_URL` is
optional: it only pre-fills the address for a build made for one ISP.
`DEBUG_API=true` shows API path / HTTP code in errors (debug builds only).

## Check

```bash
flutter analyze
```

```bash
flutter test
```

## Build

Android: Actions → **Release APK** → Run workflow (secrets listed in
`.github/workflows/release.yml`). Locally:

```bash
flutter build apk --release --obfuscate --split-debug-info=build/symbols \
  --dart-define=ERP_BASE_URL=https://your-erp-host
```

Release signing needs `android/app/key.properties` (never committed); there is
no debug-key fallback.

iPhone: needs a Mac with Xcode and an Apple Developer account. Open
`ios/Runner.xcworkspace`, set the team under Signing & Capabilities (bundle id
`net.mynet.staff`), then:

```bash
flutter build ipa --dart-define=ERP_BASE_URL=https://your-erp-host
```

Upload the `.ipa` to TestFlight (App Store Connect) and invite staff there.
CI builds iOS without signing on every PR to prove it compiles.
