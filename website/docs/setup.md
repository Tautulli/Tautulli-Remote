---
title: Setup
sidebar_label: Setup
---

# Setup

The easiest way to connect the app to your Tautulli server is to scan a QR code. If you can't scan it, you can type the details in instead.

## Before you start {#before-you-start}

- You need your own Tautulli server, and it has to be running. If you don't have Tautulli yet, [install it first](https://docs.tautulli.com/installation).
- Make sure your versions meet the [requirements](./requirements.md).
- Open Tautulli in the web browser on your phone. If the page doesn't load there, the app won't be able to connect either. Use the address that works on the phone, which can't be `localhost` or `127.0.0.1`.
- An iPhone or iPad may ask whether Tautulli Remote can find devices on your local network. Allow it, or the app can't reach a home address such as `http://192.168.1.10:8181`.
- To use the app away from home, Tautulli has to be reachable from outside your network. The Tautulli docs cover that under [How can I access Tautulli outside my home network?](https://docs.tautulli.com/frequently-asked-questions#general-q9)
- In Tautulli, go to **Settings > Web Interface** and make sure **Enable API** is on. It's on by default.

If there's a login page, basic authentication, or Cloudflare Access in front of Tautulli, read [Reverse Proxies and Authentication](./reverse-proxies.md) first.

## The setup wizard {#wizard}

The first time you start the app, a wizard takes you through five steps:

1. Register your servers. **Change Language** is here too.
2. Allow notifications.
3. Pick a theme and colors.
4. Turn on accessibility settings.
5. Read a few closing tips.

You can skip the servers and notifications steps. The buttons are icons at the bottom of the screen in Material style, and text at the top in Cupertino style.

Go all the way to the end if you allowed notifications, because quitting early doesn't save that choice.

The wizard won't come back once you finish or quit it, but everything in it is also under **Settings** in the app.

## Scan the QR code {#scan-the-qr-code}

Open Tautulli on another screen, such as a computer, and sign in as the admin.

1. In Tautulli, go to **Settings > Tautulli Remote App**.
2. Under **Registered Devices**, select **Register a new device**.
3. Check **Tautulli Address**. It has to be the address that works on your phone, in a [format the app accepts](./connection-addresses.md#address-format). If you change it, click outside the box so the QR code updates.
4. Leave this window open. The code stops working after 5 minutes, or as soon as you close the window.
5. In the app, go to **Settings** and tap **Register a Tautulli Server**. **Settings** is in the menu at the top left in Material style, and under **More** in Cupertino style. The wizard has the same button on its first step.
6. Tap **Scan QR Code**, allow the camera, and point it at the code. This fills in **Primary Connection Address** and **Device Token** for you.
7. Optional: enter a [secondary address](./connection-addresses.md#secondary-address), or tap **Add Custom HTTP Header** if your [reverse proxy](./reverse-proxies.md) needs one.
8. Tap **Register Server** in Material style, or **Save** in Cupertino style.

If the app asks whether to trust a certificate, see [Certificates](./certificates.md#self-signed).

Material (left) and Cupertino (right):

![Server Registration in Material style: Scan QR Code, the fields for the two addresses and the device token, Add Custom HTTP Header, and Register Server at the bottom right.](./images/registration_material.webp)
![The same page in Cupertino style, with Save at the top right.](./images/registration_cupertino.webp)

### When it works

The registration page closes, and your Plex server's name shows up under **Servers** in the app's settings. In Tautulli, the window closes by itself and your phone is listed under **Registered Devices**.

Registering doesn't turn on notifications. For those, continue with [Notifications](./notifications.md#registering-for-notifications). You can accept the notification terms before or after you register. The app updates your servers either way.

If you get an error instead, look it up in [Troubleshooting](./troubleshooting.md).

## Enter the details yourself {#enter-the-details-yourself}

Use this if you can't scan the code, for example because Tautulli is open on the same phone.

1. Follow steps 1 to 4 above to open the registration window in Tautulli.
2. In the app, go to **Settings** and tap **Register a Tautulli Server**.
3. In **Primary Connection Address**, enter the address that works on your phone, such as `http://192.168.1.10:8181`. [Connection Addresses](./connection-addresses.md#address-format) explains the format.
4. In **Device Token**, enter the 32 characters shown under **Device Token** in Tautulli.
5. Tap **Register Server** in Material style, or **Save** in Cupertino style.

Don't mix up the device token with the API key in Tautulli's **Web Interface** settings. The API key doesn't work in the app.

## Add another server or phone

To add a second Tautulli server, go through the same steps with that server. You can then [switch between servers](./navigation.md#switching-servers) or see [all their streams on one page](./activity.md#multiserver-activity).

Every phone or tablet has to be registered separately. On Android, your servers don't move to a new phone with a backup, and you need to register them there again.

## Register a server again {#register-again}

You'll need to do this if the device token stopped working, or if the app no longer trusts the server's certificate. To change just an address or a header, edit it in the [server settings](./settings.md#server-settings) instead.

The steps are the same as the first time, and you don't need to delete the server from the app first. The app recognizes the server and shows "Updated *server name* registration".

**Note:** The new details replace all the old ones, so enter your secondary address and custom headers again or you'll lose them.

If you can't get to Tautulli right now, you can reuse the current token as long as the phone is still listed under **Registered Devices** in Tautulli. In the app, go to **Settings**, tap the server, and long-press **Device Token** to copy it. Then [enter the details yourself](#enter-the-details-yourself), starting at step 2.
