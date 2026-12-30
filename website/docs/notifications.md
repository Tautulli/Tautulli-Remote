---
title: Notifications
sidebar_label: Notifications
---

# Notifications

Tautulli can send a notification to your phone when something happens, such as when someone starts watching. You turn notifications on in the app, then choose in Tautulli which ones you want.

## Registering for notifications {#registering-for-notifications}

If you haven't [registered your Tautulli server](./setup.md) in the app yet, do that first.

1. In the app, go to **Settings > Notification Data Privacy**.
2. Read the page, then turn on **Consent to notification data privacy**.
3. Allow notifications when your phone asks.

The status changes to **Accepted**, and the app tells every server you've registered that this phone can now receive notifications. You don't need to scan the QR code again.

If you see **Notification Permission Disabled**, tap **Go To Settings** and allow notifications for Tautulli Remote. Then go back to the app and turn the switch on again.

Tautulli won't send anything until you also [add the notification agent](#add-the-notification-agent).

### Warnings on the Settings page {#warnings-on-the-settings-page}

The app shows a warning at the top of **Settings** when something is keeping notifications from working.

**Notification Permission Disabled** means your phone doesn't allow notifications for Tautulli Remote. Tap **Go To Settings** and allow them.

**Device Has Not Registered For Notifications** means your phone couldn't register with Google's notification service. The app checks again each time you open **Settings**. In v3.6.3 and older, this warning can also mean that notifications are turned off in your phone's settings. If it stays:

1. Try another network, or turn off your VPN or ad blocker, including a DNS filter such as Pi-hole. The phone has to be able to reach Google's notification service, and an iPhone also Apple's.
2. Restart the app.

Android phones without Google Play services can't receive notifications at all.

In versions after v3.6.3, you can still register servers while this warning shows. Once your phone has registered, the app sets up notifications for them the next time you open it.

**Unable to reach the push relay** means your phone is offline or something is blocking `relay.tautulliremote.com`. Allow that name in your ad blocker, DNS filter, or firewall, then tap **Check Again**.

**Server cannot send notifications** means [Tautulli is too old](#tautulli-server-version).

**Notification Data Privacy Not Accepted** means the switch from step 2 is off. If you don't want notifications, you can dismiss the warning.

## Tautulli server version {#tautulli-server-version}

If the app says **Server cannot send notifications**, update Tautulli on the server it names. Older versions can't use the relay that delivers notifications to the app. You'll find the version you need under [Requirements](./requirements.md).

After the update, restart the app so it registers with the server again. Everything else in the app keeps working in the meantime.

## Add the notification agent {#add-the-notification-agent}

A notification agent tells Tautulli which phone to notify, and when. You set it up in Tautulli, in a web browser:

1. Go to **Settings > Notification Agents**.
2. Select **Add a new notification agent**, then **Tautulli Remote App**.
3. On the **Configuration** tab, choose your phone under **Device**. If it isn't in the list, [turn on notifications in the app](#registering-for-notifications) first. If they're already on, open **Settings** in the app. If there's a warning at the top, fix that and open the app again. If there isn't, your server may not be able to reach the relay. Allow `relay.tautulliremote.com` in its DNS filter or firewall, then restart Tautulli.
4. On the **Triggers** tab, select what you want to hear about, such as **Playback Start**, **Watched**, or **Recently Added**.
5. Select **Save**.
6. On the **Test Notifications** tab, select **Test Tautulli Remote App**. The notification should show up within a few seconds.

If the test doesn't arrive, see [Troubleshooting](./troubleshooting.md#notifications).

Each agent sends to one phone. To notify another one, select **Duplicate** and choose the other phone in the copy. The copy starts without any triggers, and you need to select those again. If you replace your phone, register the new one and choose it in the agent.

The other tabs are optional. **Text** changes what the notification says, and **Conditions** limits it, for example to certain users or libraries. The Tautulli docs have more on [Custom Notification Conditions](https://docs.tautulli.com/custom-notification-conditions).

### Pictures {#pictures}

Pictures are off by default. You can turn them on in the agent's **Configuration** tab once you've chosen the phone:

- For Android, look under **Notification Image Type** and choose **Small image (Expandable text)** or **Large image (Non-expandable text)**. Long text gets cut off with the large image.
- For an iPhone or iPad, select **Include Poster Image**.

Your phone downloads the picture from Tautulli when the notification arrives, which only works if it can reach Tautulli at that moment. With an address that only works at home, notifications you get anywhere else won't have a picture.

## What a tap opens

| Notification | Opens |
| --- | --- |
| **Watched** | [History](./history.md) |
| **Recently Added** | [Recently Added](./recently-added.md) |
| Anything else | [Activity](./activity.md) |

## Turn notifications off

To stop all of them, go to **Settings > Notification Data Privacy** in the app and turn off **Consent to notification data privacy**. If the switch turns itself back on, check your internet connection and try again.

To stop only some of them, clear their triggers in the agent in Tautulli.

Blocking notifications in your phone's settings works too. Open the app once afterward so it can tell Tautulli to stop sending.

## Privacy {#privacy}

Tautulli can't send a notification straight to a phone. It takes this route:

1. Your Tautulli server sends it to the Tautulli Remote relay, which the Tautulli team runs.
2. The relay passes it to Google Firebase Cloud Messaging. For an iPhone or iPad, Google passes it on to Apple.
3. Google or Apple delivers it to your phone.

Tautulli encrypts the title and the text before they leave your server, and only your phone can decrypt them. The relay, Google, and Apple can't read them.

That depends on Tautulli having its encryption library, which you can check on the agent's **Configuration** tab in Tautulli. It should say "The Cryptography library was found." If it says the library is missing, notifications still arrive, but the relay, Google, and Apple could read them on the way. Follow [the steps in the Tautulli docs](https://docs.tautulli.com/frequently-asked-questions#notifications-cryptography) to install it.

The relay doesn't store notifications, the address that Google uses to reach your phone, or IP addresses. For each phone, it keeps the following under a scrambled ID:

- how many notifications the phone got on its most recent active day, and whether it runs Android or iOS, until 30 days pass without a notification
- the same for each day the phone got notifications, for 3 months
- a log line with the result of each request, for up to 7 days

Cloudflare hosts the relay and keeps a sample of request details, including IP addresses, for 31 days.

The full list is in the [privacy policy](https://github.com/Tautulli/Tautulli-Remote/blob/main/docs/legal/privacy-policy.md).
