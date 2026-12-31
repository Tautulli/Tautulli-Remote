---
title: Privacy and Permissions
sidebar_label: Privacy and Permissions
---

# Privacy and Permissions

The app doesn't need an account, has no ads, and doesn't track you. For the full details, read the [privacy policy](https://github.com/Tautulli/Tautulli-Remote/blob/main/docs/legal/privacy-policy.md) and the [terms of use](https://github.com/Tautulli/Tautulli-Remote/blob/main/docs/legal/terms-of-use.md).

## What leaves your phone

The app gets its data straight from your own Tautulli server. Your server addresses, device tokens, and custom headers stay on the phone and only go to the server they belong to.

It also contacts a few other services:

| For | Contacts | When |
| --- | --- | --- |
| [Notifications](./notifications.md#privacy) | The Tautulli Remote relay, Google, and Apple | Only after you turn them on. The app checks that the relay can be reached even before that. |
| Crash reports | Google | When the app hits an error, unless you [turn them off](#crash-reports) |
| Announcements | tautulli.com | When the app starts |
| Update check | Google Play or the App Store | When the app starts and, on Android, when you return to it |
| Profile pictures | Plex | When a page shows them |
| QR code scanner on Android | Google | When you scan a code. The scanner sends usage and diagnostic data, not pictures. |
| Donations | Google or Apple, and RevenueCat | When you open **Donate** |

If you use the app away from home, connect to your server with `https` or a VPN. With plain `http`, other people on the network could read what the app sends, including your device token.

## Permissions {#permissions}

| Permission | Why | If you say no |
| --- | --- | --- |
| Camera | To scan the QR code when you add a server. Pictures aren't saved or sent anywhere. | [Type the details](./setup.md#enter-the-details-yourself) instead. |
| Notifications | To show notifications from Tautulli. The app asks when you [turn them on](./notifications.md#registering-for-notifications). | Everything else works. |
| Local network, on iPhone and iPad only | To reach Tautulli at a home address, such as `http://192.168.1.10:8181`. | Home addresses don't work in the app, even if they open in Safari. |

The app doesn't ask for your location, contacts, photos, or microphone. If you want to change a permission later, use your phone's settings.

## Turn off crash reports {#crash-reports}

When the app crashes or hits an error, it sends a report to Google Firebase, which helps with fixing bugs. The app removes server addresses and tokens first, but it can miss one that's written in an unusual way.

To stop the reports, turn off **Settings > Advanced > Send Crash Reports** in the app, then restart the app. Any reports that haven't been sent yet are deleted. If you turn it back on, that also takes effect the next time the app starts.

## Hide private details in screenshots {#hide-details}

Before you share a screenshot, turn on **Settings > Advanced > Mask Sensitive Info**. It hides user names, profile pictures, IP addresses, locations, server addresses, and device tokens.

It doesn't hide media titles, the name of the player in a history entry, or the custom headers on a server's page. Server names still show up in some places too. Don't share the **Data Dump** page at all, because it shows your custom headers with their passwords and keys.
