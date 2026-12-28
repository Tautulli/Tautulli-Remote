---
title: Settings
sidebar_label: Settings
---

# Settings

These are all the settings in the app, in the order they appear. To get there, open the menu and tap **Settings** in Material style, or tap **More**, then **Settings** in Cupertino style. The settings are the same in both unless noted.

Material (left) and Cupertino (right):

![The Settings page in Material style with two servers, the button to register a server, and the first groups of settings.](./images/settings_material.webp)
![The same page in Cupertino style.](./images/settings_cupertino.webp)

If there's a banner at the top of the page, there's an app update available or your [notifications](./notifications.md) need some attention.

## Server settings {#server-settings}

**Servers** lists your Tautulli servers, each with the address it's using now. Tap a server to change its settings.

To add a server, tap **Register a Tautulli Server** and follow [Setup](./setup.md).

To change the order, touch and hold a server, then drag it. The server switcher and the [multiserver Activity page](./activity.md#multiserver-activity) use the same order.

### Connection Details

- **Primary Connection** is the server's main address.
- **Secondary Connection** is an optional second address for when the first one doesn't answer. See [Secondary address](./connection-addresses.md#secondary-address).

The one with a dot is the address in use. Tap an address to change it, or touch and hold it to copy it. To remove the secondary address, clear the field and tap **Save**.

### Device tokens {#device-tokens}

The **Device Token** is the key this device uses to get data from Tautulli. Keep it private, because anyone who has it and can reach your server can use it too. Touch and hold the row to copy it.

You can't edit a token. If yours stopped working, for example because the device was deleted in Tautulli, get a new one:

1. Tap **Register a Tautulli Server** and [register the server again](./setup.md#register-again). You don't have to delete it first.
2. Enter your secondary address and custom headers again, if you use them. Registering replaces the old ones, even if you leave them empty.

### Custom HTTP Headers

These are extra headers the app sends to this server, at both addresses. You only need them if something in front of Tautulli asks for them, such as a login.

To add one, tap **Add Custom HTTP Header**, then choose **Basic Authentication** or **Custom**. Tap a header to change it, or tap the X next to it to delete it.

[Reverse proxies](./reverse-proxies.md#custom-headers) explains what to enter.

### Other

- **Open X in browser**, where X is your server's name, opens Tautulli at the address in use. Touch and hold to open the other address, if you've set one.
- **Clear X Image Cache** makes Tautulli download its posters and artwork again, which helps when the app shows [the wrong artwork](./faq.md#why-is-the-artwork-wrong-or-out-of-date). In v3.6.2 it always clears the server the app is set to, so [switch to the right server](./navigation.md#switching-servers) first.

### Delete a server

Tap the trash icon at the top of the server's page. This only removes the server from the app. To remove the device from Tautulli as well, open **Settings > Tautulli Remote App** in Tautulli, click the device, and click **Delete**.

## Settings & Operations

The last three rows here, Advanced, Appearance, and Accessibility, open pages of their own, which are covered further down.

### Server Timeout {#server-timeout}

How long the app waits for an answer from Tautulli: 3, 5, 8, 15, or 30 seconds. The default is 15.

Raise it if a slow server gives you timeout errors. The app waits this long for each address. If you often can't reach your primary address, a shorter timeout gets you to the secondary one sooner.

### Activity Refresh Rate

How often the Activity page refreshes by itself: every 5, 7, 10, 15, or 20 seconds. The default is **Disabled**.

## Advanced {#advanced}

### Double Back To Exit

Android only. With this on, going back from a main page, such as Activity or History, only closes the app if you do it twice within two seconds. Off by default.

### Mask Sensitive Info

Hides user names and pictures, IP addresses, locations, server addresses, and device tokens, so turn it on before you share a screenshot. Off by default.

**Note:** It doesn't hide everything. [Hide private details in screenshots](./privacy.md#hide-details) lists what still shows, such as the values of custom headers.

### Show Archived Data

Includes archived users and libraries, and their history, in lists, statistics, and graphs. Off by default. You archive them in Tautulli, and it has to be a recent version, listed in [Requirements](./requirements.md). Since v3.6.2.

### Multiserver Activity Page

Shows the streams from all your servers on one Activity page. Off by default. It doesn't change anything if you only have one server. See [Activity](./activity.md#multiserver-activity).

### Library Media Full Refresh

When this is on and you pull down to refresh a library's media, Tautulli also updates its own copy of the list from Plex. On by default. Try turning it off if refreshing a large library takes too long. See [Refreshing a library](./libraries.md#refreshing-a-library).

### Home Page

Material style only. This is the page the app opens on: Activity, History, Recently Added, Libraries, Users, Statistics, or Graphs. The default is **Activity**. Cupertino style always opens on Activity.

### Language

The language of the app, which changes as soon as you pick one. Anything that hasn't been translated yet shows up in English, and you can [help translate it](./contributing.md#translate).

### Send Crash Reports

Sends a report to Google Firebase when something goes wrong in the app, so the cause can be fixed. On by default. Restart the app after you change it. See [Turn off crash reports](./privacy.md#crash-reports).

### Clear App Image Cache

Deletes the posters and artwork stored on your phone or tablet. The app downloads them again when it needs them.

## Appearance {#appearance}

### Styles

**Material** or **Cupertino**. See [App styles](./navigation.md#app-styles).

### Themes

- **Tautulli** uses Tautulli's colors. This is the default.
- **Dynamic** uses a color you choose under **Dynamic Color**. In Cupertino style, it only changes the accent color.

Both themes are dark. There's no light theme.

### Dynamic Color

You can only use these with the **Dynamic** theme.

- **System Color** takes the color from your phone's own theme. On by default. Not available on iPhone and iPad.
- **Custom Color** lets you pick a color or enter its hex code. Turn off **System Color** first.

### Enhancements

**High Contrast** makes the background black. In Material style, it also makes text white. Off by default.

## Accessibility {#accessibility}

- **Atkinson Hyperlegible Next** switches to a font designed for readers with low vision. Off by default.
- **High Contrast** is the same setting as in Appearance.
- **Disable Image Backgrounds** removes the artwork behind cards and details pages, which makes text easier to read. Off by default.

## Help & Support {#help-and-support}

- **Documentation** opens this site in your browser. Up to v3.6.2, it's called Wiki and opens the old wiki, which links here.
- **Discord** and **Reddit** open the Tautulli community, where you can ask questions.
- **Bugs/Feature Requests** opens the app's issue list on GitHub.
- **Logs** shows what the app has recorded about itself and about notifications. See [Export the logs](./support.md#export-the-logs).

Read [Asking for support](./support.md) before you post a question.

## More

- **Notification Data Privacy** explains how notifications reach you, and it's where you give or withdraw consent. See [Notifications](./notifications.md#privacy).
- **Changelog** lists what changed in each version. It also opens once after an update.
- **Help Translate** links to the translation site and to the form for requesting a language.
- **Data Dump** lists details about your device, settings, and servers.

**Note:** Don't share the **Data Dump** page. It shows the values of custom headers, which can include a password. Export the logs instead.

## About

In Material style, these rows are at the end of **More**. In Cupertino style, they have their own **About** section.

- **About** (Material) or **Tautulli Remote** (Cupertino) shows the app's version.
- **License** (Cupertino) opens the app's license. In Material style, the license is named in **About**.
- **Terms of Use** and **Privacy Policy** open in your browser.
