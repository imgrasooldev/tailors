# Publishing TailorBook on Google Play

TailorBook was set up from day one to pass Play review with the least
paperwork: it has **no account, no server, no ads SDK, no analytics SDK and
no internet permission** in release builds. Everything below is what you
type into Play Console.

## 1. Before the first upload (one time)

1. **Package name.** `applicationId` in
   `apps/tailorbook/android/app/build.gradle.kts` is `com.tailorbook.app`.
   It can never change after the first upload. If you own a domain, use it
   (e.g. `pk.yourshop.tailorbook`), and also change `namespace` and the
   Kotlin package folder of `MainActivity.kt`.
2. **Upload key** (keep it forever, back it up twice, never commit it):

   ```powershell
   keytool -genkeypair -v -keystore $HOME\tailorbook-upload.jks -keyalg RSA -keysize 4096 -validity 10000 -alias upload
   ```

   Then create `apps/tailorbook/android/key.properties` (git-ignored):

   ```properties
   storePassword=<the password you chose>
   keyPassword=<the password you chose>
   keyAlias=upload
   storeFile=C:/Users/<you>/tailorbook-upload.jks
   ```

   Play App Signing (on by default) keeps the real signing key at Google;
   this file only signs uploads.
3. **Fonts for PDFs (recommended).** Put `NotoSans-Regular.ttf`,
   `NotoSans-Bold.ttf` and `NotoNaskhArabic-Regular.ttf` (free, OFL, from
   fonts.google.com) in `apps/tailorbook/assets/fonts/`. Invoices then show
   Urdu / Arabic names. Without them PDFs fall back to a Latin-only font.

## 2. Build the release

```powershell
cd apps/tailorbook
flutter build appbundle --release --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols
```

Upload `build/app/outputs/bundle/release/app-release.aab`. Bump the version
for every upload: `dart run melos run version:bump -- build` (or edit
`version:` in `apps/tailorbook/pubspec.yaml`, e.g. `1.0.1+2`).

Test on a real phone first, in **airplane mode**:

```powershell
flutter install --release --dart-define-from-file=env/prod.json
```

## 3. Permissions (what the release APK asks for)

| Permission | Why | When it is asked |
|---|---|---|
| `POST_NOTIFICATIONS` | Delivery / trial reminders | First time the tailor saves an order with a due date, after an in-app explanation. Saying no never blocks anything. |
| `RECEIVE_BOOT_COMPLETED` | Scheduled reminders survive a restart | Not a runtime prompt |
| `USE_BIOMETRIC` | Optional app lock (Settings → Security) | Only if the user turns the lock on |

Deliberately **not** used: `INTERNET` and `ACCESS_NETWORK_STATE` (removed
with `tools:node="remove"`), exact alarms (need a special declaration),
camera, storage, contacts, location, phone state. Backup files are saved and
opened through the system file picker, which needs no permission.

No sensitive-permission declaration form is needed.

## 4. Data safety form

Answer exactly this (true for the code in this repository):

- **Does your app collect or share any of the required user data types?**
  → **No.**
  Customer names, phone numbers and measurements are entered by the tailor
  and stay in the app's private database on the phone. Nothing is sent to
  you or any third party. ("Collected" in Play's sense means sent off the
  device to the developer.)
- **Is all of the user data collected by your app encrypted in transit?**
  → Not applicable (nothing is transmitted).
- **Do you provide a way for users to request that their data is deleted?**
  → Yes: uninstalling, or Settings → Backup / app data clearing, removes
  everything; individual customers and orders can be deleted in the app.

Android Auto Backup is enabled (`backup_rules.xml`): the phone owner's own
Google backup may include the database so a new phone gets it back. This is
the user's own backup, not collection by the developer.

If you later add Firebase Analytics, Crashlytics, ads or a cloud sync,
**update this form first** (and `ios/Runner/PrivacyInfo.xcprivacy`).

## 5. Other Play Console sections

- **Privacy policy URL** — required even for offline apps. Host the text in
  [privacy-policy.md](privacy-policy.md) (GitHub Pages, Google Sites or any
  free page) and paste the link. Optionally put the same URL in
  `env/prod.json` → `PRIVACY_POLICY_URL` so it shows in Settings → About.
- **App access** — "All functionality is available without special
  access" (there is no login).
- **Ads** — "No, my app does not contain ads."
- **Content rating** — Utility / productivity; answer "No" to every
  question → rated Everyone / 3+.
- **Target audience** — 18+ (business tool). Not designed for children.
- **News app / COVID / Government** — No.
- **Financial features** — "My app doesn't provide any financial features"
  (it records the shop's own cash book; it does not move money).
- **Health** — No.
- **Category** — Business. Tags: Productivity, Small business.

## 6. Store listing (copy-paste)

**App name (30):** `TailorBook: Tailor Measurement`

**Short description (80):**
`Offline tailor diary: customers, measurements, orders, invoices & reminders.`

**Full description:**

```text
TailorBook is the digital diary for tailors, boutiques and fashion designers.
Everything works 100% offline — no signup, no internet, no monthly server.

✂ MEASUREMENTS FOR EVERY GARMENT
Shalwar kameez, kurta, sherwani, waistcoat, ladies suit, saree blouse,
lehenga, abaya, thobe, two/three-piece suit, blazer, formal shirt, dress
pant, gown, kids wear, school & office uniforms, alterations — 50 ready
templates, plus your own garments and fields. Inches or centimetres, with
¼ ½ ¾ fractions. Every change is kept, so you can compare old and new sizes.

👨‍👩‍👧 CUSTOMERS & FAMILIES
Customer profiles with WhatsApp, VIP tags, family members, full order and
payment history and outstanding balance.

🧾 ORDERS, INVOICES & PAYMENTS
Multi-piece orders with design choices (collar, cuff, pocket, daman,
shalwar style, lapel…), advance and balance, express orders, discounts and
tax. Professional PDF invoices on A4, A5 or 80 mm thermal printers. Send
order confirmations and "ready for pickup" messages on WhatsApp.

🧵 WORKSHOP BOARD
See every piece from cutting to stitching, finishing, trial and ready. One
tap moves a piece forward.

📊 DASHBOARD & REPORTS
Today's deliveries, overdue orders, monthly income, expenses and profit.

🔒 PRIVATE BY DESIGN
Your customers' data never leaves your phone. Optional fingerprint lock and
backup to a file you control.

Available in English and اردو.
```

**Graphics:** 512×512 icon → `apps/tailorbook/assets/brand/icon_preview.png`
is a preview; export `icon.png` at 512×512 for the console. Feature graphic
1024×500 and at least 2 phone screenshots are needed (take them from the
running app: Dashboard, Measurement editor, Order detail, Invoice PDF,
Workshop board).

## 7. Release checklist

- [ ] `dart run melos run check --no-select` is green
- [ ] Tested on a low-end Android phone in airplane mode
- [ ] Urdu (RTL) screens checked
- [ ] `key.properties` + keystore backed up outside git
- [ ] Privacy policy hosted and linked
- [ ] Data safety answered as above
- [ ] Internal testing track first, then closed testing (new personal
      developer accounts must run a closed test with 12 testers for 14 days
      before production access)
