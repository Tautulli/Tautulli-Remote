---
title: Troubleshooting
sidebar_label: Troubleshooting
---

# Troubleshooting

Most of this page is a list of the error messages you can get in the app. For problems that don't come with a message, try [Address not accepted](#address-not-accepted), [QR code does not scan](#qr-code), [Notifications](#notifications), or [Wrong or old data](#wrong-data).

In versions after v3.6.3, most pages that show an error have two buttons. **Retry** tries again, and **Get Help** opens the section for that error on this page.

For most connection errors, start by opening the same address in the web browser on your phone. If Tautulli doesn't open there either, the problem is the address, your network, or the server, and not the app. To see the address, go to **Settings** in the app and tap the server.

If nothing here helps, [ask for support](./support.md).

## No network connectivity {#error_message_connection}

Your phone isn't connected to a network. Turn on Wi-Fi or mobile data, and make sure airplane mode is off.

On the Announcements page, it can also mean that the app couldn't reach tautulli.com.

Up to v3.6.3, you also get this when your phone is online but the app can't reach your server. If that's what happened, go through the list for [Can't reach the server](#error_message_server_unreachable). Newer versions can often tell you more, with one of the three errors below that list.

## Can't reach the server {#error_message_server_unreachable}

Your phone is on a network, but the app couldn't connect to Tautulli at the server's address.

Check these in order:

1. Make sure Tautulli is running and your phone's internet connection works.
2. Make sure you're on the right network. An address such as `http://192.168.1.10:8181` only works at home. Anywhere else, you'll need to connect to your VPN or add a [secondary address](./connection-addresses.md#secondary-address).
3. Compare the address with the one that works in your browser: `http` or `https`, the name or IP address, and the port. If the server's IP address changed, enter the new one. An address that starts with `http` when the server wants `https` often gives this error.
4. On an iPhone or iPad, the app needs permission to use your local network. If Tautulli opens in Safari but not in the app, go to **Settings > Privacy & Security > Local Network** on the device and turn on Tautulli Remote.
5. Look for a firewall that's blocking Tautulli. If it opens on the computer it runs on but not on any other device, allow its port, usually `8181`, in that computer's firewall.

## Server address not found {#error_message_host_not_found}

Your phone couldn't look up the name in the server's address.

- Check the name for typos.
- A name from your home network, such as `nas.lan`, doesn't work anywhere else. Connect to your VPN, or add a [secondary address](./connection-addresses.md#secondary-address).
- If the name works on your computer but not on your phone, use the server's IP address instead. Some phones can't look up names that end in `.local`.
- Make sure your phone's internet connection works. Without one, it can't look up any name.
- If it's your own domain, check that it hasn't expired and still points to your server.

## Connection refused {#error_message_connection_refused}

Your phone found a device at the server's address, but nothing there accepts connections on that port.

1. Make sure Tautulli is running.
2. Compare the port with the one that works in your browser. It's `8181` unless you changed it in Tautulli.
3. If the server's IP address changed, another device may be using the old one. Enter the new address.
4. If Tautulli runs in Docker, make sure the container publishes its port.

If the error is "Tautulli refused the connection", that's [a different one](#error_message_no_password).

## Secure connection failed {#error_message_tls}

The address starts with `https`, but the app couldn't set up a secure connection.

Usually the server doesn't use `https` on that port. Tautulli itself doesn't unless you turned it on, so an address with its own port, such as `https://192.168.1.10:8181`, probably has to start with `http`. If you use a reverse proxy, check that you have the proxy's port and not Tautulli's.

If `https` is right, the server may ask for something the app can't do, such as a [client certificate](./reverse-proxies.md).

## Connection to server timed out. {#error_message_timeout}

The server didn't answer in time. If you have two addresses, the app tried both.

- If it happens on every page, the address probably doesn't work from where you are. Go through the list for [Can't reach the server](#error_message_server_unreachable).
- If it's only on some pages, or now and then, Tautulli is slow to answer. Check that Tautulli can reach your Plex server, and restart Tautulli. Then choose a longer time in **Settings > Server Timeout** in the app.
- If it happens when you refresh a library, see [Refreshing a library](./libraries.md#refreshing-a-library).

## Failed to connect to server {#error_message_server}

Something in front of Tautulli wants a username and password, or didn't accept the ones you entered. Add or correct them as described in [Basic authentication](./reverse-proxies.md#basic-authentication) or [Custom headers](./reverse-proxies.md#custom-headers). Your Tautulli login doesn't go there.

Up to v3.6.3, the text below this error can also be "Please verify your connection settings." The next four errors have replaced that one, so go through those instead.

## The server answered with an error {#error_message_server_error}

The text below it is what the server said.

A sentence such as "Unable to retrieve user list." usually comes from Tautulli itself. Look for more in [Tautulli's logs](https://docs.tautulli.com/asking-for-support#how-can-i-share-my-logs) from the same time. "Check the logs for errors" also means Tautulli's logs, and not the ones in the app.

If there's only a code, it often comes from something in front of Tautulli:

- **HTTP 400:** If the address starts with `http`, try it with `https`. Some servers answer this way when they only accept `https`.
- **HTTP 403:** Cloudflare, or another service, is blocking the app. For Cloudflare Access, [check the service token](./reverse-proxies.md#cloudflare-access).
- **HTTP 429:** The app sent too many requests for the service's limit. Wait a few minutes.
- **HTTP 500:** Tautulli or the proxy ran into a problem. Look in the logs of both.

## This address didn't lead to Tautulli {#error_message_not_tautulli}

Something answered at the server's address, but it wasn't Tautulli. Up to v3.6.3, this is usually "Bad API Response". It's one of these:

- The address leads somewhere else. Open it in a browser and make sure you get Tautulli, and not your router, your NAS, or another app. Check the port.
- The end of the address is wrong. It needs the path if Tautulli runs under one, such as `/tautulli`. Take off anything else, such as `/home`.
- There's a login page in front of Tautulli, which the app can't use. See [Login pages](./reverse-proxies.md#login-pages).

## Tautulli isn't responding {#error_message_gateway}

Your reverse proxy, or a service such as Cloudflare, answered. It couldn't get an answer from Tautulli.

1. Make sure Tautulli is running. After a restart or an update, give it a minute.
2. Open the address in a browser. If you get an error page there too, the problem is between the proxy and Tautulli. Check that the proxy sends requests to the right IP address and port, then restart it.

## Tautulli's API is turned off {#error_message_api_disabled}

The app gets everything through Tautulli's API. In Tautulli, go to **Settings > Web Interface**, turn on **Enable API**, and save.

## Bad API Response {#error_message_bad_api_response}

Tautulli answered when you registered, but something the app needs was missing. Update Tautulli and try again.

Up to v3.6.3, you also get this when [the address didn't lead to Tautulli](#error_message_not_tautulli).

## Certificate verification failed {#error_message_certificate_verification}

The app doesn't trust your server's certificate and won't connect.

- If it worked before, the certificate was probably renewed or replaced. [Register the server again](./setup.md#register-again), and tap **Trust** when the app asks. See [renewed certificates](./certificates.md#renewals).
- When the error comes back every few months, your server is probably sending an [incomplete certificate chain](./certificates.md#incomplete-chain), or the name on the certificate isn't the one in your address.
- If you just changed the address to `https`, the app hasn't asked you about its certificate yet, because it only does that while you register. Register the server again with the new address.

Before you tap **Trust**, read [Certificates](./certificates.md#self-signed) to see when it's safe.

## TLS/SSL Certificate is Expired {#error_message_certificate_expired}

Your server's certificate is past its end date. The app never accepts an expired certificate, even one you trusted before.

1. Make sure the date on your phone is right.
2. Renew the certificate on the server or the reverse proxy.
3. Restart the program that uses the certificate, so it loads the new one.
4. If you tapped **Trust** for the old certificate, [register the server again](./setup.md#register-again).

## Invalid Device Token {#error_message_invalid_api_key}

Tautulli doesn't recognize the device token that the app sent.

When this happens while you're registering a server, it's usually one of these:

- The code is too old. It stops working after 5 minutes, or as soon as you close the window in Tautulli. Open a new one and scan again.
- You made a typo in the token, or used Tautulli's API key. The app needs the **Device Token** from the registration window.

If the server worked before, your phone is no longer listed under **Registered Devices** in Tautulli. [Register the server again](./setup.md#register-again). You don't need to delete it from the app first, but you do need to enter your secondary address and custom headers again.

## Tautulli refused the connection {#error_message_no_password}

Your Tautulli has no admin password, and without one it only accepts connections from its own network. To set one, open Tautulli on your home network and go to **Settings > Web Interface**. Enter an **Admin Username** and an **Admin Password**, save, and restart Tautulli when it asks. You don't enter them in the app.

Getting this at home usually means you're connecting through a reverse proxy, which is covered under [No password set](./reverse-proxies.md#no-password).

Tautulli itself may also have started asking for a password you never set. That's a temporary one it made when it was updated to 2.19.0, and you'll find it in [Tautulli's log](https://docs.tautulli.com/frequently-asked-questions#general-q14).

## Server version does not meet requirements {#error_message_server_version}

Your Tautulli is too old for the app. Update Tautulli, then register the server again. The version you need is listed in [Requirements](./requirements.md).

## Invalid custom header {#error_message_invalid_header}

One of the custom headers for this server is written in a way that can't be sent. To fix it, go to **Settings** in the app, tap the server, then tap the header.

- **Header Key** is just the name, such as `CF-Access-Client-Id`. It can't have a colon or spaces in it.
- **Header Value** can only have plain letters, digits, and symbols. Accents, emoji, and curly quotes don't work.

See [Custom headers](./reverse-proxies.md#custom-headers).

## Failed to terminate stream {#error_message_terminate_stream_failed}

The stream has probably ended already. Pull down on the Activity page to refresh it.

If it's still there, try again. Stopping a stream needs Plex Pass on the Plex account that Tautulli is signed in with. See [Termination caveats](./activity.md#termination-caveats).

## No servers are configured {#error_message_no_servers}

The app has no Tautulli server to show. [Add yours](./setup.md).

## Unable to determine this device's notification token {#error_message_push_token_unavailable}

You only get this error in v3.6.3 and older. Newer versions register the server anyway, and set up its notifications once your phone can register for them, so updating the app fixes this.

When notifications are turned on, the older versions need an ID from Google before they can register a server, and they couldn't get one. If you can't update:

1. Check your internet connection.
2. Turn off your VPN or ad blocker, or try another network. Something may be blocking Google's notification service. If you use a DNS filter such as Pi-hole, look in its log for blocked Google names, such as `firebaseinstallations.googleapis.com`, and allow them.
3. Restart the app and register the server again.

Android phones without Google Play services can't receive notifications. To register the server without them in v3.6.3 or older, block notifications for Tautulli Remote in the phone's settings first.

## Unable to identify this device {#error_message_device_id_unavailable}

The app needs an ID from your phone to register, and it didn't get one. After a restart, an iPhone doesn't provide the ID until you've unlocked it. Unlock the phone, then restart the app.

## Unknown error {#error_message_generic}

Something went wrong that the app has no message for. Update the app and try again. If it keeps happening, [export the logs](./support.md#export-the-logs) and [ask for support](./support.md).

## Failed to initialize database {#error_message_database_init}

The app can't open its own storage on your phone, which is where it keeps your servers.

Restart your phone and open the app again. If that doesn't help, [ask for support](./support.md) before you uninstall the app. Uninstalling deletes your servers and settings.

## Missing required API parameters {#error_message_invalid_params}

This is a bug in the app, and there's nothing to fix in your setup. [Export the logs](./support.md#export-the-logs), [ask for support](./support.md), and say which page you were on.

## Address not accepted {#address-not-accepted}

The app says "Enter a valid URL format", or "Leave blank or enter a valid URL format" for a secondary address. It checks how the address is written before it tries to connect.

- Start with `http://` or `https://`, in lowercase.
- Remove any spaces at the start and the end. Keyboards often add one.
- Use an IP address or a full name with a dot, such as `tautulli.lan`. A single word such as `tautulli` doesn't work.
- Don't use a name with an underscore in it.

There are examples under [Address format](./connection-addresses.md#address-format).

If the app says "Must be 32 characters long", the problem is the device token, not the address. It's missing a character or has one too many. Look for a space at the start or the end, which is easy to miss.

## QR code does not scan {#qr-code}

- If there's no camera picture, allow the camera for Tautulli Remote in your phone's settings, then open the scanner again.
- If nothing happens, hold the phone so the whole code is inside the square. The code has to be dark on a white background. A dark mode extension in your browser can change the colors, in which case you need to turn it off for Tautulli.
- **Unsupported QR Code** means you scanned a different code. Use the one in the window that opens in Tautulli when you select **Register a new device**.
- If it scans but the server isn't added, you still need to tap **Register Server** in Material style, or **Save** in Cupertino style. The code only fills in the address and the token.
- If it scans but you get an error, look for the error on this page. The code stops working after 5 minutes.

You can always [type the details](./setup.md#enter-the-details-yourself) instead.

## Notifications {#notifications}

### Nothing arrives

1. In the app, open **Settings**. If there's a warning about notifications at the top, [fix that first](./notifications.md#registering-for-notifications).
2. In Tautulli, go to **Settings > Notification Agents** and open the agent for your phone. If there isn't one, [add it](./notifications.md#add-the-notification-agent).
3. Check **Device**. After you replace or reset a phone, the agent can still point to the old one.
4. On the **Test Notifications** tab, select **Test Tautulli Remote App**.

If the test arrives, the agent works but nothing is setting it off. Select what you want on the **Triggers** tab, and make sure nothing on the **Conditions** tab is blocking it.

If the test doesn't arrive, go to **Settings > Logs > Notification Logs** in the app:

- If the test is listed, your phone received it but didn't show it. Check your phone's notification settings and its Do Not Disturb or Focus mode.
- If it isn't listed, look at [Tautulli's logs](#notification-log-messages).

On Android, an app you closed with **Force stop** won't receive anything until you open it again.

### The notification only says "Tautulli Notification"

Your phone got a notification it couldn't read, because the server is no longer in the app or its device token changed.

- [Register the server again](./setup.md#register-again) if you still use it.
- If you removed it from the app on purpose, go to **Settings > Tautulli Remote App** in Tautulli and delete your phone under **Registered Devices**.

When the server isn't in the app, only an iPhone or iPad shows this. Android shows nothing at all. On both, **Notification Logs** has an entry with "No registered server matches".

### There is no picture

1. Turn on [pictures](./notifications.md#pictures) in the agent. They're off by default.
2. Make sure your phone can open Tautulli from where you are, because it gets the picture from your server when the notification arrives.

When a picture fails, **Notification Logs** shows "Image failed" and the reason.

### A warning triangle next to your phone in Tautulli {#device-warning}

In Tautulli, go to **Settings > Tautulli Remote App** and point at the triangle under **Registered Devices** to see what it says. It's only about notifications, so the rest of the app keeps working.

| Message | What to do |
| --- | --- |
| **Notification Registration Validation Failed** | Tautulli couldn't check the phone with the relay. Allow `relay.tautulliremote.com` in the DNS filter or firewall of your server, then restart Tautulli. |
| **Not Registered for Notifications. Update Tautulli Remote.** | Update the app, then close it and open it again. |
| **Unofficial or Unknown App** | The phone's registration for notifications is no longer valid. Open the app on that phone. If you don't use the phone anymore, delete it in Tautulli. |

### Messages in Tautulli's logs {#notification-log-messages}

In Tautulli, select the gear at the top right, then **View Logs**. Look for these messages around the time of your test.

| Message | What to do |
| --- | --- |
| `notification sent to device` | Tautulli did its part. Check your phone. |
| `notifications are disabled for this device` | [Turn on notifications](./notifications.md#registering-for-notifications) in the app and in your phone's settings. If there's a warning at the top of **Settings** in the app, fix that too. Then open the app again. |
| `the push token is no longer valid` | Open the app on the phone. If you replaced or reset the phone, choose the new one in the agent. |
| `the device is not registered for notifications` | Update the app, then close it and open it again. |
| `Unable to send Tautulli Remote app notification: device not registered` | The phone was deleted in Tautulli. Register it again if you need to, then choose it in the agent. |
| `failed.`, and the next line is a connection error | Tautulli can't reach the relay. Allow `relay.tautulliremote.com` in the DNS filter or firewall of your server. |
| `the push relay returned status code` | The relay or Google has a problem. Try again later. |
| `notifications are being rate limited` or `the daily notification limit has been reached` | Too many notifications. Turn off some triggers. |
| `the notification is too large to deliver` | Shorten the text on the agent's **Text** tab. |
| `Cryptography library is missing` | Notifications work but aren't [encrypted](./notifications.md#privacy). |

## Wrong or old data {#wrong-data}

Nearly everything you see in the app comes from Tautulli. Look at the same thing in Tautulli in a web browser first. If it's wrong there too, the [Tautulli docs](https://docs.tautulli.com/frequently-asked-questions) may have the answer.

If it's only wrong in the app:

- Pull down on the page to load the latest data. A few pages don't refresh this way, and for those you need to restart the app.
- Check which server is selected, if you have more than one. See [Switching servers](./navigation.md#switching-servers).
- [Refresh the library](./libraries.md#refreshing-a-library) when new media is missing from it, or deleted media is still there.
- A missing user or library may be archived in Tautulli. Turn on **Settings > Advanced > Show Archived Data** in the app.
- For an old poster or picture, tap **Settings > Advanced > Clear App Image Cache**. If that doesn't help, [switch to the server](./navigation.md#switching-servers) the picture is from, go to **Settings**, tap the server, and tap **Clear *server name* Image Cache**, which makes Tautulli get its pictures again too.
- For an old server name or [date format](./faq.md#how-do-i-change-the-date-or-time-format), restart the app, wait a few seconds, and restart it again.

### Pictures don't load {#missing-pictures}

When the app can't load a poster or profile picture, it shows an exclamation mark instead.

- Posters come from your Plex server, through Tautulli. If most of them are missing, make sure Plex is running and Tautulli can reach it, then restart the app. If it's only one item, Plex may not have a picture for it, or the item was deleted from Plex.
- Profile pictures usually come from Plex's website, and so does **Location** in the details of a stream or play. If the pictures are missing or the app says "Failed to lookup location", Plex may have an outage. Check [Plex's status page](https://status.plex.tv) and try again later. If it's only one user, open that user in Tautulli, select the pencil next to their name, and check **Profile Picture URL**.
