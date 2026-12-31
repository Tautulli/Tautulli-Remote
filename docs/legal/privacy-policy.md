# Tautulli Remote Privacy Policy

**Effective date:** December 28, 2026

This policy explains what information the Tautulli Remote app, the Tautulli Remote push notification relay, and the Tautulli Remote documentation website handle, why, and what choices you have. It covers version 3.6.2 and later of the app on every platform (iPhone, iPad, iPod touch, Mac computers with Apple silicon, Apple Vision Pro, and Android), the relay at `relay.tautulliremote.com`, and the documentation website at `docs.tautulliremote.com`.

It does not cover your Tautulli server, Plex, the tautulli.com website, or other companies' services. Each of those has its own privacy practices.

## Summary

- **No account.** You never give us your name, email address, or any login to use the app.
- **No ads and no tracking.** The app shows no ads, doesn't use your device's advertising identifier, and doesn't track you across other companies' apps or websites. Apart from crash reports and the relay's usage statistics described below, we collect nothing about how you use the app. We don't sell your information or share it for advertising.
- **Your server details stay on your device.** Server addresses, device tokens, and custom headers are sent only to the server they belong to. The one exception: a crash report can contain a server address that our automatic filter missed (see [Crash reports](#crash-reports)).
- **The app mostly talks to your own Tautulli server.** A few features contact other services:
  - push notifications (our relay, Google, and, on Apple devices, Apple)
  - crash reports (Google)
  - donations (Apple or Google, and RevenueCat; web donations are made on GitHub Sponsors or Ko-fi)
  - announcements, update checks, and Plex profile pictures

  Each one is described below.
- **Notification content is end-to-end encrypted when your Tautulli server supports it,** so our relay, Google, and Apple can't read it.

## Who we are

Tautulli Remote is developed and published by **Derek Rivard**, a member of the Tautulli team ("we", "us"). We decide how the information described here is used, and we operate the relay. You can reach us at **drivard100@gmail.com**.

Tautulli Remote is not affiliated with or endorsed by Plex, Inc.

## Information that stays on your device

The app stores the following on your device:

- **Server connection details:** each server's name and identifiers, its connection addresses, the device token Tautulli issued to the app (which works like a password for your server), and any custom headers you added (which may contain credentials for a reverse proxy).
- **Settings,** including the fingerprints of any self-signed certificates you chose to trust.
- **App logs,** used for troubleshooting. They can include server names, media titles, Plex user IDs, and sometimes IP addresses.
- **A notification log** of up to 50 recent deliveries.
- **A cache of artwork and profile pictures.**

We can't see any of this. Server connection details are excluded from device backups.

You can clear the logs under **Settings > Help & Support > Logs**, and uninstalling the app deletes all of this data. The app also writes its log lines to your device's system log. Those copies are kept and removed by your operating system, not by the app.

If you choose **Export logs**, the app creates a text file and opens your device's share sheet. Where the file goes is up to you. Exported logs can contain details about your server and its users, so review them before sharing.

## Information the app sends to your Tautulli server

Everything you see in the app comes from your Tautulli server, using the address and device token you entered. When the app registers with a server, it also sends:

- a device identifier from your operating system (the Android ID on Android, and on Apple devices the identifier Apple provides to each developer)
- the device name: the model name on Android, and on Apple devices the name the system reports to apps. On iOS and iPadOS 16 and later, that's a generic name such as "iPhone"; on iOS 15, it's the name you gave the device, which may include your name.
- whether the device runs iOS or Android, and the app version
- the device's push notification token, or a marker saying notifications are turned off

Your Tautulli server keeps this in its list of registered devices, along with when the device was last seen. Whoever runs that server, usually you, controls this information. Only the push token and platform also reach us, through the relay described below.

Removing a server in the app only deletes it from your device. To remove the device from Tautulli, delete it in Tautulli under **Settings > Tautulli Remote App**.

Your server also holds information about other people, such as your Plex users' names, IP addresses, approximate locations, and viewing history. The app displays it to you but doesn't send it to us.

The registration details are sent as part of the web address. If you connect to your server over plain HTTP rather than HTTPS, they travel unencrypted, along with everything else the app exchanges with your server, and proxies or web servers in between may record them. Use HTTPS when you can.

## Push notifications

Push notifications are optional. The app only sets them up after you turn on **Consent to notification data privacy** (in the setup wizard, or under **Settings > More > Notification Data Privacy**) and allow notifications on your device.

### How a notification reaches you

1. Google's Firebase Cloud Messaging (FCM) gives the app a push token. The app sends this token only to your Tautulli servers and to our relay.
2. When Tautulli has a notification for you, your server encrypts it with AES-256-GCM. The key is derived from your device token, which only your server and your device know. The server sends the encrypted message and your push token to our relay. Tautulli also asks the relay to check that a push token is still valid when a device registers and when Tautulli starts.
3. The relay passes the message to FCM. FCM delivers it to Android devices, or hands it to Apple's push notification service (APNs) for iPhones, iPads, and other Apple devices. If your device is offline, Google or Apple may hold the message for up to 3 days.
4. The app decrypts the message on your device. Poster images are downloaded directly from your Tautulli server.

### What can be read along the way

- **Encrypted:** the notification's title, text, and details such as the media, user, and session it's about.
- **Not encrypted:**
  - the push token
  - whether the device is iOS or Android
  - a random identifier for your Tautulli server
  - the size of the encrypted message
  - on Apple devices, the placeholder text "Tautulli Notification" that the app replaces once it has decrypted the message
- **If your Tautulli server can't encrypt.** This happens when its encryption library is missing; Tautulli warns about this in its notification settings. Notifications are then sent unencrypted. Their content passes in readable form through our relay, Google, and (on Apple devices) Apple, protected only by the encrypted (HTTPS) connections between services. The relay still doesn't store or log it.

### What our relay keeps

The relay's own code never stores push tokens, notification content, Tautulli server identifiers, or IP addresses. It keeps only:

- **A per-device counter,** stored under a scrambled form of the push token (a SHA-256 hash) that can't be turned back into the token. It holds:
  - the number of notifications delivered on the device's most recent active day
  - whether the device is iOS or Android
  - the "relay device ID": the hash's first 16 characters, shown on the app's **Settings > More > Data Dump** page

  The counter is used to set, and later apply, a fair-use limit. It is deleted once the device has gone 30 full days (UTC) without a delivered notification.
- **Daily usage statistics:** for each device on each day it receives notifications, the date, platform, relay device ID, and number of notifications. We use them to understand how the relay is used and to set fair-use limits. They are kept for 3 months.
- **Operational logs:** one line per request with its outcome (for example "delivered") and the relay device ID, kept for up to 7 days.

The relay runs on Cloudflare Workers. Cloudflare processes the IP address of every connection in order to route it and protect the service. That includes your Tautulli server's address when it sends a notification or checks a token, and your device's address when the app contacts the relay.

The relay uses these addresses only for rate limits that reset every minute. We've switched off Cloudflare's per-request Worker logs, which would include IP addresses. Cloudflare's security analytics still keeps a sample of requests, including IP addresses, for 31 days, and we can view it in our Cloudflare dashboard.

The app contacts the relay itself in two cases:
- to check that the relay is reachable, for example when you open Settings
- when you open the Data Dump page, it sends its push token so the relay can report today's notification count; that lookup appears in the logs like any other request

### Before you turn notifications on

The app includes Google's Firebase Cloud Messaging software, which stays off until you give consent. Until then, the app creates no push token and registers with neither Google nor, on Apple devices, Apple's push notification service. When you consent, this software creates a push token and sends Google basic information such as the app version, device model, operating system version, language, and time zone.

### Turning notifications off

Turn off **Consent to notification data privacy** at any time. The app then deletes its push token with Google and tells your Tautulli servers that notifications are off. You can also delete the device in Tautulli.

If you turn off notifications for Tautulli Remote entirely in your device settings, they stop being shown. The next time you open or return to the app, it starts telling your Tautulli servers that notifications are off, and it tries again each time you open or return to the app until every server has been told. Until a server is told:

- it keeps sending notifications through our relay, Google, and (on Apple devices) Apple;
- on Android, the app still receives and decrypts them, adds them to the notification log, and downloads any poster images from your server.

Turning off only some notification settings, such as a notification category or alert style, hides notifications without telling your servers. To stop them right away, turn off consent in the app or delete the device in Tautulli.

If you turn notifications back on in your device settings, the app sends your servers its push token again the same way.

Once notifications stop reaching a device, our relay deletes its counter after 30 full days (UTC) without a delivered notification.

## Crash reports

The versions of the app published in the App Store and Google Play send crash reports, and reports about some non-fatal errors, to Google Firebase Crashlytics so we can find and fix bugs. A report contains:

- the error and where in the app's code it happened
- the app version, device model, operating system version, and the device's state at the time, such as free memory and disk space, screen orientation, and whether the device is rooted or jailbroken
- random identifiers for this installation of the app (a Crashlytics installation ID and a Firebase installation ID)
- when the app was opened, which is used to calculate how often the app crashes

Reports don't include your name, email address, or any account. Before a report is sent, the app removes the server addresses, API keys, and media identifiers it can recognise in error messages. This filtering is automatic and can miss things, such as a server address written in an unusual form.

Crashlytics deletes reports after 90 days. Because reports aren't linked to you, we can't find or delete a particular person's reports before then.

### Objecting to crash reports

We rely on our legitimate interest in keeping the app working to send crash reports. You have the right to object: turn off **Send Crash Reports** under **Settings > Advanced**. The app then stops sending crash reports and deletes, without sending, any it has stored but not yet sent.

## Donations

Donating is optional and unlocks nothing in the app. You can donate in the app, through Apple or Google, or on the web, through GitHub Sponsors or Ko-fi.

### In-app donations

- **Payment.** Apple (App Store) or Google (Google Play) handles payment under its own terms and privacy policy. We never receive your card or billing details.
- **RevenueCat.** We use RevenueCat to process donations and keep track of recurring donations. When you open the Donate page, the app connects to RevenueCat.
  - RevenueCat creates an anonymous ID for your installation of the app.
  - It receives your purchase receipts, your IP address, and basic information such as your platform, device model, operating system and app version, preferred languages, and store country and currency.
  - On Apple devices, RevenueCat also receives the identifier Apple provides to each developer for your device, the same one your Tautulli server gets.
  - The app never sends RevenueCat your advertising identifier.
- **What we receive.** From the stores and RevenueCat we receive transaction records: the product, price, date, transaction or order IDs, device type or model, and location. Apple provides the country or region. Google Play provides the country and, in some countries, the city, state, and postal code. We don't receive your name or contact details.
  - Google Play lets us look up an order by the buyer's email address if you give it to us, for example when you ask about a refund.
- **Retention.** We keep transaction records as long as we need them for accounting and tax purposes. Apple, Google, and RevenueCat keep their records under their own policies.

### Web donations

On Android, and on Apple devices whose App Store account is in the United States, the Donate page also links to GitHub Sponsors and Ko-fi. A link opens in your browser or the relevant app. The app sends nothing to GitHub or Ko-fi itself, and these donations don't go through RevenueCat.

- **Payment.** GitHub or Ko-fi, and the payment service you use there, handle payment under their own terms and privacy policies. We never receive your card details.
- **What we receive.** The amount and date of your donation, and:
  - **GitHub Sponsors:** your GitHub username, even for a private sponsorship. GitHub doesn't give us your email address.
  - **Ko-fi:** the name or username you give Ko-fi, your email address, and any message you add. If you pay through PayPal or Stripe, they may also share payment details with us, such as your name and email address.
- **Retention.** We keep these records as long as we need them for accounting and tax purposes. GitHub, Ko-fi, and the payment services keep their records under their own policies.

## Other connections the app makes

- **Announcements.** Each time it starts, the app downloads a small announcements file from tautulli.com. The website is hosted on GitHub Pages behind Cloudflare, which receive your IP address and standard request details, as with any website visit.
- **Update check.** Each time it starts, the app checks the App Store or Google Play for a newer version, which can show Apple or Google your IP address. On Android, the check can repeat when you return to the app.
- **Plex profile pictures.** Pictures of your Plex users are loaded directly from Plex's servers (plex.tv), which see your IP address.
- **Links you open.** Links to Tautulli's websites (tautulli.com and docs.tautulli.com), Plex, GitHub (the issue tracker, GitHub Sponsors, and these legal documents), Ko-fi, Discord, Reddit, Weblate, Google Firebase, the GNU website, and the app stores open in your browser or the relevant app, and those sites' own policies apply. The app also links to our documentation website, which the next section covers.

## The documentation website

The documentation website, `docs.tautulliremote.com`, is hosted by Cloudflare, which receives your IP address and standard request details, as with any website visit. Cloudflare's security analytics keeps a sample of requests, including IP addresses, for 31 days, and we can view it in our Cloudflare dashboard.

The website has no ads, cookies, or tracking scripts, and its search runs in your browser. Your browser may remember your display choices, such as the light or dark theme, on your device.

## Camera and other permissions

- **Camera:** used only to scan the QR code Tautulli shows when you add a server. Camera images are processed on your device and are never stored or sent anywhere.
  - On Android, scanning uses Google's ML Kit, which runs on your device. ML Kit sends Google diagnostic and usage information about the scanner, such as device and app details, an installation identifier, and performance data, but not images or what was scanned.
- **Notifications:** used to show push notifications (see above).

The app doesn't ask for access to your location, contacts, photos, or microphone, and doesn't use your advertising identifier.

## When you contact us

If you email us, or post on Discord, Reddit, GitHub, or Weblate, we receive what you send, such as your email address and message, and use it to help you. Those platforms' privacy policies apply to what you post there.

We keep emails in our mailbox for future reference; ask us and we'll delete yours.

## Summary table

| Information | Why | Legal basis (EEA/UK) | Who receives it | How long |
|---|---|---|---|---|
| Server details, settings, logs, and image cache | To run the app | — | Nobody; it stays on your device | Until you delete it or uninstall the app |
| Device ID, device name, platform, app version, and push token | To connect to your server and send you notifications | — (whoever runs your server is responsible for it) | Your Tautulli server. The push token and platform also reach our relay (see the rows below) | Until the server's admin removes the device |
| Push token, Firebase installation ID, and basic app and device details | To deliver notifications | Consent | Google, Apple (on Apple devices), and our relay | Until the token is deleted or expires, under Google's and Apple's retention |
| Notification content (encrypted, or readable if your server can't encrypt) | To deliver notifications | Consent | Our relay, Google, and (on Apple devices) Apple, in transit only | Not stored by the relay; up to 3 days with Google or (on Apple devices) Apple if your device is offline |
| Relay counter: hashed ID, platform, and latest daily count | To set, and later apply, fair-use limits | Legitimate interests | Our relay, hosted by Cloudflare | Deleted after 30 full days (UTC) without a delivered notification |
| Relay usage statistics: date, platform, relay device ID, and count | To understand usage and set fair-use limits | Legitimate interests | Cloudflare (Analytics Engine) | 3 months |
| Relay logs: relay device ID and outcome | To operate and troubleshoot the relay | Legitimate interests | Cloudflare | Up to 7 days |
| IP addresses of connections to the relay | Routing, rate limiting, and preventing abuse | Legitimate interests | Cloudflare | Rate-limit counters: 1 minute. Sampled security analytics: 31 days |
| IP addresses of visitors to the documentation website | Showing the website and preventing abuse | Legitimate interests | Cloudflare | Sampled security analytics: 31 days |
| Crash reports | To find and fix bugs | Legitimate interests | Google (Firebase Crashlytics) | 90 days |
| Donation records | To process donations; accounting and tax | Contract; legal obligation | In-app: Apple or Google, and RevenueCat. Web: GitHub or Ko-fi, and the payment service you use. And us | As long as needed for accounting and tax; the stores, RevenueCat, GitHub, and Ko-fi under their policies |
| Requests for announcements, update checks, and Plex profile pictures | App features | Legitimate interests | GitHub and Cloudflare (tautulli.com), Apple or Google, and Plex | Under their policies |
| QR scanner diagnostics (Android) | Google's diagnostics for ML Kit | Legitimate interests | Google | Under Google's policies |
| Support messages | To help you | Legitimate interests | Us, and the platform you used | Until you ask us to delete them |

## Service providers and other companies

**Service providers.** These process information for us under data processing terms that require them to keep it secure and to use it only to provide their services to us. We confirm that they, and Google for ML Kit, protect it at least as well as this policy describes.
- **Google Firebase:** Crashlytics and Cloud Messaging. See [Firebase privacy](https://firebase.google.com/support/privacy) and the [Google Privacy Policy](https://policies.google.com/privacy).
- **Cloudflare:** runs the relay and hosts the documentation website. See the [Cloudflare Privacy Policy](https://www.cloudflare.com/privacypolicy/).
- **RevenueCat:** donation processing. See the [RevenueCat Privacy Policy](https://www.revenuecat.com/privacy).

**Independent companies.** These handle information under their own privacy policies:
- **Apple and Google:** app stores, payments, push delivery on Apple devices, update checks, and ML Kit on Android. See the [Apple Privacy Policy](https://www.apple.com/legal/privacy/), the [Google Privacy Policy](https://policies.google.com/privacy), and the [ML Kit terms](https://developers.google.com/ml-kit/terms).
- **Plex:** profile pictures. See [Plex privacy](https://www.plex.tv/about/privacy-legal/).
- **GitHub and Cloudflare:** host tautulli.com. See the [GitHub privacy statement](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement).
- **GitHub and Ko-fi:** web donations. See the [GitHub privacy statement](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement) and the [Ko-fi privacy policy](https://more.ko-fi.com/privacy).
- **Whoever runs your Tautulli server.**

We're based in the United States, and these companies process information in the United States and other countries. Where the law of the European Economic Area, the United Kingdom, or Switzerland requires it, these transfers rely on one of two safeguards: the provider's certification under the EU-U.S. Data Privacy Framework (and its UK and Swiss extensions), or Standard Contractual Clauses in the provider's data processing terms. Ask us for a copy of these safeguards.

## Your choices and rights

**Your choices:**
- **Notifications:** turn them off at any time.
- **Crash reports:** turn them off at any time.
- **Donations:** don't donate.
- **Logs:** clear them in the app.
- **Your Tautulli server:** remove the device in Tautulli.
- **Everything else:** uninstall the app.

**Your rights.** Wherever you live, you can ask us what information we hold about you, and ask us to correct or delete it. Depending on where you live, the law may also give you the right to:
- restrict or object to how we use your information
- receive a copy in a portable format
- withdraw your consent at any time, without affecting anything done before

Email drivard100@gmail.com. We'll respond within one month.

There are no accounts, and most of what we handle isn't linked to anyone, so we often can't tell which records are yours:
- Crash reports can't be traced to a person.
- If you send us the relay device ID from **Settings > More > Data Dump**, we can tell you what relay usage statistics we hold for it. Note it before turning notifications off, because it's only shown while they're on. Those statistics can't be deleted individually; they expire after 3 months.
- The relay counter is deleted once your device has gone 30 full days (UTC) without a delivered notification.
- Web donation records are linked to your GitHub username or the details you gave Ko-fi. Tell us those and we can find them.

If you're in the European Economic Area or the United Kingdom, you can also complain to your local data protection authority.

## Additional information for the EEA and UK

- **Controller.** The controller of the information described here is Derek Rivard (drivard100@gmail.com).
- **Legitimate interests.** Our legitimate interests are:
  - keeping the app stable
  - running the relay reliably and fairly, and protecting it from abuse
  - providing the documentation website, and protecting it from abuse
  - telling you about updates and announcements
  - showing your Plex users' profile pictures
  - answering your messages
  - the QR scanner's diagnostics
- **Providing information is up to you.** Without server details the app can't connect to your server. Without consent you won't get push notifications.
- **No automated decisions.** We don't make automated decisions about you or build profiles of you.

## Additional information for US residents

- We don't sell personal information, share it for cross-context behavioural advertising, or use it for targeted advertising.
- We don't collect sensitive personal information.
- The app doesn't track you across other companies' apps or websites, and doesn't let other companies do so through it. Because nothing is tracked, there is nothing for Do Not Track signals to change.

## Security

- Server connection details stay in the app's private storage on your device and are excluded from backups.
- Notification content is end-to-end encrypted when your Tautulli server supports it.
- The relay stores only hashed identifiers, and Cloudflare's per-request Worker logs, which would include IP addresses, are switched off.
- Connections to the relay and our service providers use HTTPS.
- Only the developer has administrative access to the Firebase, Cloudflare, and RevenueCat accounts.
- Connections to your Tautulli server use whatever address you set up, so use HTTPS when you can.

No method of storing or sending information is completely secure, but we work to protect what we handle.

## Children

The app is a tool for people who run or use a Tautulli server. It isn't directed at children, and we don't knowingly collect personal information from children under 13, or under the minimum age set by the law where they live.

If you believe a child has sent us personal information, contact us and we'll delete it.

## Changes to this policy

When we change this policy, we'll publish the new version here and update the effective date. For significant changes, we'll also announce them in the app or in the release notes before they take effect.

Earlier versions are kept in this document's public [history on GitHub](https://github.com/Tautulli/Tautulli-Remote/commits/main/docs/legal/privacy-policy.md).

## Contact

Derek Rivard
drivard100@gmail.com
