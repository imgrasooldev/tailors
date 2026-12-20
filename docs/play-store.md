# Publishing TailorBook on Google Play

TailorBook was set up from day one to pass Play review with the least
paperwork: it has **no account, no server, no ads SDK, no analytics SDK and
no internet permission** in release builds. Everything below is what you
type into Play Console.

## 1. Before the first upload (one time)

1. **Package name.** `applicationId` in
   `apps/tailorbook/android/app/build.gradle.kts` is `com.tailorbook.diary`.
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

Add **English (en-US)** as the default language and **Urdu (ur)** as a
translation. Graphics are ready in `apps/tailorbook/store/` (8 phone
screenshots per language at 1080×1920, `feature_graphic*.png`
1024×500, `icon_512.png`).

### English

**App name (max 30):** `TailorBook - Tailor Diary`

**Short description (max 80):**
`Offline tailor diary: measurements, orders, karigar wages & stitching guide.`

**Full description:**

```text
TailorBook is the complete digital diary for tailors, boutiques and
fashion designers. It works 100% offline: no signup, no internet, no
monthly fee for a server. Your customers' data never leaves your phone.

✂ MEASUREMENTS FOR EVERY GARMENT
Shalwar kameez, kurta, sherwani, waistcoat, ladies suit, frock, anarkali,
lehenga, saree blouse, abaya, two/three-piece suit, blazer, office shirt,
dress pant, kids wear and uniforms: 50+ ready templates, plus your own
garments and fields. Inches or cm with ¼ ½ ¾. Old sizes are kept, so you
can compare.

🧾 ORDERS, ADVANCE & BALANCE
Multi-piece orders with design choices (collar, cuff, pocket, daaman,
shalwar style…), advance, balance, discount and express surcharge. A
delivery calendar warns you before you overbook a day. Professional PDF
invoices and WhatsApp messages: order confirmed, ready for pickup, balance
reminder.

🧵 WORKSHOP & KARIGAR WAGES
Move every piece from cutting to stitching, trial and ready. Assign pieces
to your karigars with their per-piece rate: their wages are calculated
automatically. Record advances and payments and share a payslip on
WhatsApp or PDF.

📦 NEVER FORGET A PICKUP
See how many days each ready order has been waiting, which rack it is on,
and send pickup reminders in one tap.

📚 LEARN STITCHING & NEW TRENDS
Step-by-step lessons (office shirt, dress pant, shalwar, kameez, kurta,
waistcoat, frocks, fitting and alterations), a design library of classic
styles, and a season guide of new trends with the measurements and
stitching method for each.

👥 CUSTOMERS & KHATA
Customer profiles with WhatsApp, VIP, full order and payment history and
an account (khata) with the outstanding balance. Import your old register
from Excel / CSV.

📊 REPORTS & BACKUP
Today's deliveries, late orders, monthly income, expenses and profit.
Backup to a file you keep, and an optional fingerprint lock.

Available in English and اردو.
```

### اردو (ur)

**App name:** `ٹیلر بُک: درزی کی ڈائری`

**Short description:**
`بغیر انٹرنیٹ درزی ڈائری: ناپ، آرڈر، کاریگر کی اجرت اور سلائی گائیڈ`

**Full description:**

```text
ٹیلر بُک درزیوں، بوتیک اور فیشن ڈیزائنرز کی مکمل ڈیجیٹل ڈائری ہے۔ یہ
مکمل طور پر بغیر انٹرنیٹ کے چلتی ہے: نہ سائن اپ، نہ انٹرنیٹ، نہ ماہانہ
فیس۔ آپ کے گاہکوں کا ڈیٹا آپ کے فون سے باہر نہیں جاتا۔

✂ ہر کپڑے کا ناپ
شلوار قمیض، کرتا، شیروانی، واسکٹ، لیڈیز سوٹ، فراک، انارکلی، لہنگا،
ساڑھی بلاؤز، عبایا، ٹو/تھری پیس سوٹ، بلیزر، آفس شرٹ، ڈریس پینٹ، بچوں
کے کپڑے اور یونیفارم: 50 سے زیادہ تیار نمونے، اور اپنے کپڑے اور خانے
بھی۔ انچ یا سینٹی میٹر، ¼ ½ ¾ کے ساتھ۔ پرانے ناپ محفوظ رہتے ہیں۔

🧾 آرڈر، ایڈوانس اور بقایا
کئی پیس والے آرڈر، ڈیزائن کی تفصیل (کالر، کف، جیب، دامن، شلوار کا
انداز…)، ایڈوانس، بقایا، رعایت اور ایکسپریس چارج۔ ڈیلیوری کیلنڈر بتاتا
ہے کہ کس دن کتنا کام ہے۔ پی ڈی ایف رسید اور واٹس ایپ پیغامات۔

🧵 ورکشاپ اور کاریگر کی اجرت
ہر پیس کو کٹائی سے سلائی، ٹرائل اور تیار تک چلائیں۔ پیس کاریگر کو دیں،
فی پیس ریٹ سے اجرت خود بنتی ہے۔ ایڈوانس اور ادائیگی لکھیں اور پے سلپ
واٹس ایپ پر بھیجیں۔

📦 تیار آرڈر یاد رہیں
ہر تیار آرڈر کتنے دن سے پڑا ہے، کس ریک پر ہے، اور ایک ٹیپ میں گاہک کو
یاد دہانی۔

📚 سلائی سیکھیں اور نئے ٹرینڈ
آفس شرٹ، ڈریس پینٹ، شلوار، قمیض، کرتا، واسکٹ، فراک، فٹنگ اور
آلٹریشن کے مرحلہ وار سبق، پرانے مقبول ڈیزائن، اور نئے سیزن کے ٹرینڈ
— ہر ایک کے ناپ اور سلائی کے طریقے کے ساتھ۔

👥 گاہک اور کھاتہ
گاہک کی پروفائل، واٹس ایپ، وی آئی پی، تمام آرڈر اور ادائیگیاں اور
کھاتہ۔ پرانا رجسٹر Excel / CSV سے منگوائیں۔

📊 رپورٹ اور بیک اپ
آج کی ڈیلیوری، لیٹ آرڈر، مہینے کی آمدن، خرچ اور منافع۔ اپنی فائل میں
بیک اپ اور فنگر پرنٹ لاک۔

انگریزی اور اردو دونوں میں۔
```

## 7. Release checklist

- [ ] `dart run melos run check --no-select` is green
- [ ] Tested on a low-end Android phone in airplane mode
- [ ] Urdu (RTL) screens checked
- [ ] `key.properties` + keystore backed up outside git
- [ ] Privacy policy hosted and linked: GitHub → repo Settings → Pages →
      Deploy from a branch → `feat/tailorbook-mvp` (or `main` after merge),
      folder `/docs` → https://imgrasooldev.github.io/tailors/privacy/
- [ ] Data safety answered as above
- [ ] Internal testing track first, then closed testing (new personal
      developer accounts must run a closed test with 12 testers for 14 days
      before production access)
