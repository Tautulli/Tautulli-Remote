---
title: FAQ
sidebar_label: FAQ
---

# FAQ

If something isn't working, start with [Troubleshooting](./troubleshooting.md). The questions here are about everything else.

## The app

### What is Tautulli?

[Tautulli](https://tautulli.com/) is a separate program that runs on a computer or server, monitors your Plex Media Server, and keeps a record of who watches what. Tautulli Remote shows you that information on your phone, and needs a working Tautulli to do it. See [how to install Tautulli](https://docs.tautulli.com/installation).

### Which app is the official one?

It's called Tautulli Remote, and you can get it on the [App Store](https://apps.apple.com/us/app/tautulli-remote/id1570909086) and [Google Play](https://play.google.com/store/apps/details?id=com.tautulli.tautulli_remote). Those are the only two places. It isn't on F-Droid, and there's no APK to download. Tautulli links to the same two pages under **Settings > Tautulli Remote App**. Other apps with similar names aren't covered here.

### Why can't I get the newest version yet?

New versions usually go out gradually, and it can take about a week until everyone has one. On Android, check Google Play again in a few days. On an iPhone or iPad, open the app's page in the App Store, where you can often update before it happens by itself.

### Is it free, and where do donations go?

Yes, the app is free and open source. Donations support its development, but they're optional and don't unlock anything. Section 6 of the [Terms of Use](https://github.com/Tautulli/Tautulli-Remote/blob/main/docs/legal/terms-of-use.md) explains how to cancel a recurring one.

### Does it work without Plex Pass?

Yes. The only thing that needs Plex Pass is [stopping a stream](./activity.md#terminating-a-stream), and it has to be on the Plex account that Tautulli is signed in with.

### Does it work on iPad and Android tablets?

Yes. There's no separate tablet layout, but on a wide screen, Activity shows its cards in two or three columns and media grids fit more posters in each row.

The app works in landscape on Android and iPad. On most iPhones, it always stays upright.

### Is there a widget or a watch app?

No, there's no widget on Android, iPhone, or iPad, and no app for Apple Watch or Wear OS.

### My language is missing or only partly translated

The app is translated by volunteers, and anything they haven't gotten to yet shows up in English. You can [help translate it or ask for a new language](./contributing.md#translate).

## Servers and devices

### I got a new phone. How do I move my servers?

You can't move them with a backup, because the app keeps their tokens out of it. You'll need to set up the new phone from scratch:

1. [Register your server](./setup.md#scan-the-qr-code) on the new phone.
2. If you want notifications, [turn them on](./notifications.md#registering-for-notifications) on the new phone. Then select it in your [notification agent](./notifications.md#add-the-notification-agent) in Tautulli.
3. In Tautulli, open **Settings > Tautulli Remote App**, click the old phone, and click **Delete**.

### Does deleting the app or a server also remove my device from Tautulli?

No. To remove it, open **Settings > Tautulli Remote App** in Tautulli, click the device, and click **Delete**. Do this if you lose your phone, too, since its token stops working as soon as you delete the phone there.

### Why does the app not go back to my primary address?

It sticks with the last address that worked and only changes when that one fails. See [Secondary address](./connection-addresses.md#secondary-address).

### Can I use it with someone else's server?

Only if the owner lets you register your device with their Tautulli. Signing in with your Plex account isn't enough.

If you're the owner, only register people you trust. A registered device can see the activity and history of every user.

## Your data

### Why are the numbers different from Plex?

The numbers in the app come from Tautulli, which keeps its own records. It [can't import plays from before it was installed](https://docs.tautulli.com/frequently-asked-questions#history-q5), and it [misses plays while it isn't running](https://docs.tautulli.com/frequently-asked-questions#history-q4).

If the app doesn't match what you see in Tautulli itself, pull down to refresh the page in the app.

### How do I change the date or time format?

The app uses the formats from Tautulli, so that's where you change them:

1. In Tautulli, go to **Settings > General**.
2. Change **Date Format** or **Time Format**, then save. For dates such as 12/31/2026, enter `MM/DD/YYYY`. For 12-hour time, enter `h:mm a`.
3. Restart the app, wait a few seconds, and restart it again. The first time, it only gets the new format from Tautulli.

Put only the time in **Time Format**. If the date is in there too, the app shows letters such as `YYYY` in its dates.

The dates on Graphs and the **Aired** date in an item's details follow the app's language instead.

### Why is the artwork wrong or out of date?

Tautulli keeps its own copy of posters and artwork, and that copy can be old. To have it download them again:

1. If you have more than one server, [switch to the one](./navigation.md#switching-servers) with the wrong artwork.
2. Open **Settings**, tap the server, and tap **Clear X Image Cache**, where X is the server's name.

If you see an exclamation mark where a picture should be, see [Pictures don't load](./troubleshooting.md#missing-pictures).

### Can I see old notifications?

Not in the app. Its **Notification Logs** page only shows when each one arrived, whether it was encrypted, and whether there was a problem with it. To read them again, open Tautulli in a browser, select the gear at the top right, then **View Logs**, and open the **Notification Logs** tab.

### Can I delete or restore users and libraries in the app?

No, you have to do that in Tautulli. See [how to bring back a deleted user or library](https://docs.tautulli.com/frequently-asked-questions#general-q12). The app can show [archived users and libraries](./settings.md#advanced), though.

### Where did synced items go?

Plex replaced its old Sync feature with Downloads, which works differently. Because of that, the synced items page was removed from both Tautulli and Tautulli Remote. It left the app in v3.0.0.
