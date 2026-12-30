---
title: Asking for Support
sidebar_label: Asking for Support
---

# Asking for Support

You can get help on Discord and Reddit. It goes a lot faster if you try a few things first and include the right details.

## Check these first

1. Update the app and Tautulli. Many problems are already fixed in a newer version.
2. Open Tautulli in your phone's web browser, using the same address as in the app. If it doesn't open there either, the problem is with your server or your network.
3. Look for your error message or problem in [Troubleshooting](./troubleshooting.md).
4. If you see the same problem when you open Tautulli in a browser, follow [Asking for Support](https://docs.tautulli.com/asking-for-support) in the Tautulli docs instead.

## Export the logs {#export-the-logs}

The app keeps a log of what it does and any errors it gets. To save a copy:

1. Make the problem happen again so it's in the log.
2. In the app, go to **Settings > Logs > App Logs**. In Cupertino style, **Settings** is under **More**.
3. Tap the sliders icon at the top right.
4. Tap **Export logs**, then choose where to save or send the file.

Don't clear the logs before you export them.

If the app stops at **Settings failed to load.** or **Unknown error with settings.**, tap **Logs** on that screen instead of going through **Settings**, then follow the steps from **App Logs**. Include its message in your request. For the app's version, tap **Data Dump** on that screen. You can share a screenshot of it, because there it leaves out your servers and their custom headers. If you don't see **Logs** there, update the app.

If the problem is with notifications, include the [logs from Tautulli](https://docs.tautulli.com/asking-for-support#how-can-i-share-my-logs) too. Also add a screenshot of **Settings > Logs > Notification Logs** in the app, because those aren't in the exported file.

## What to include

- What you did, what you expected, and what happened instead
- The exact text of the error message
- When it started, and anything that changed around that time
- The version of the app. In Material style, it's under **Settings > About**. In Cupertino style, it's on the **Settings** page under **About**.
- The version of Tautulli
- Your phone model and its Android or iOS version
- How you connect: at home or away, and whether you use a VPN, a reverse proxy, or a service such as Cloudflare
- The exported logs

## Remove private details

Look through the exported file before you share it. It can contain the name of your server, media titles, user IDs, and IP addresses.

Never post your device token, passwords, or custom headers. Don't share the **Data Dump** page either, because it shows custom headers in full. Before you take any screenshots, turn on [**Mask Sensitive Info**](./settings.md#advanced).

## Where to ask

For help with a problem, ask on [Discord](https://tautulli.com/discord) or [Reddit](https://www.reddit.com/r/Tautulli/).

Bugs and feature requests go on [GitHub](https://github.com/Tautulli/Tautulli-Remote/issues). Search the existing issues first, and if you're not sure it's a bug, ask on Discord.

You'll also find these links in the app, under **Help & Support** on the **Settings** page.
