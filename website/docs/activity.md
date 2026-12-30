---
title: Activity
sidebar_label: Activity
---

# Activity

Activity shows what's playing on your Plex server right now. It loads again each time you open the page or come back to the app, and you can pull down to refresh it yourself.

If you have more than one server, you'll only see the [active server](./navigation.md#switching-servers) unless you turn on the [Multiserver Activity Page](#multiserver-activity).

## What the page shows

Material (left) and Cupertino (right):

![Activity in Material style with streams from two servers. Each server has a heading, a summary, and a card for each stream. One stream is buffering and one is paused.](./images/activity_material.webp)
![The same streams on the Activity page in Cupertino style, with the tabs at the bottom.](./images/activity_cupertino.webp)

The summary at the top has the number of streams, how they're being played, and their total bandwidth. LAN is traffic inside your own network, and WAN is everything else.

Below that, each stream gets its own card:

- The poster goes dark and gets a symbol when the stream is paused or buffering.
- The icons on the right show the type of device, the type of media, and [how the stream is played](#stream-types).
- Next to the user you'll see the time left, or the channel if it's live TV.
- The bar at the bottom shows how far along playback is. When Plex is transcoding, a second color shows how much it has already converted.

### How a stream is played {#stream-types}

| Name | Icon | What Plex does |
| --- | --- | --- |
| **Direct Play** | ![A play symbol in a circle](./images/icon_direct_play.svg) | Sends the file as it is |
| **Direct Stream** | ![Three staggered lines](./images/icon_direct_stream.svg) | Repackages the file without converting the video or audio |
| **Transcode** | ![Two bars stacked like servers in a rack](./images/icon_transcode.svg) | Converts the video, the audio, or both, which is the most work for your server |

## Refresh automatically

The page can also refresh on a timer, which is off until you turn it on. Go to **Settings > Activity Refresh Rate** and pick 5, 7, 10, 15, or 20 seconds.

With a timer set, the time left on a playing stream counts down every second between refreshes. Refreshing stops while the app is in the background and picks up again when you come back.

## Stream details

Tap a card to open its details. This is what some of the rows mean:

- **Ends At** is when the item finishes if it plays to the end without a pause.
- **Container**, **Video**, **Audio**, and **Subtitle** show how each part is played. When Plex converts a part, the original format is before the arrow and the new one is after it. **HW** means Plex uses hardware for that step.
- **IP Address** starts with a closed padlock when the connection is secure and an open one when it isn't.
- **Bandwidth** is what Plex estimates the stream needs, so it can be [higher than the quality](https://docs.tautulli.com/frequently-asked-questions#history-q12).

With automatic refresh on, this page stays up to date and closes when the stream ends.

The buttons at the top right open the user, open the [media details](./media.md), and [terminate the stream](#terminating-a-stream).

Material (left) and Cupertino (right):

![Details of a stream in Material style. At the top right are a person, an info symbol, and a red X. Below are the progress and rows such as Quality, Video, and Bandwidth.](./images/stream_details_material.webp)
![The same stream in Cupertino style, with the same three buttons at the top right.](./images/stream_details_cupertino.webp)

### Location

**Location** is looked up from the IP address and can be wrong. It says "Unknown" if Plex has no location for the address. It isn't shown when the viewer has a private address, such as one on your own network.

To hide names, IP addresses, and locations, for example before you share a screenshot, turn on [**Mask Sensitive Info**](./settings.md#advanced).

## Terminating a stream {#terminating-a-stream}

You can stop someone's stream from the app if the Plex account that Tautulli is signed in with has Plex Pass. The viewer doesn't need it.

1. Tap the stream on the Activity page.
2. Tap the red X at the top right.
3. To tell the viewer why, type a **Terminate Message**. If you leave it empty, they'll see "The server owner has ended the stream."
4. Tap **Terminate**.

The app shows **Termination request sent to Plex**, and the Activity page refreshes 5 seconds later.

If there's no red X, either that account doesn't have Plex Pass or the stream is a photo. If you only just got Plex Pass, restart Tautulli, then restart the app. In Material style, the X still won't show up right away. Open another page from the menu, go back to Activity, and tap the stream again.

### Termination caveats {#termination-caveats}

Plex doesn't report back whether it stopped the stream. The app can only tell you that the request was sent.

The stream may stay in the list for a little while. If it's still there after the page refreshes, pull down to refresh again.

If you see **Failed to terminate stream**, the stream may have already ended. See [Troubleshooting](./troubleshooting.md#error_message_terminate_stream_failed).

## Multiserver activity {#multiserver-activity}

To see the streams from all your servers on one page, turn on **Settings > Advanced > Multiserver Activity Page**. It's off by default.

Each server gets its own heading and summary. When one of them can't be reached, the error shows up under its heading and the rest still load.

This only changes the Activity page. Every other page still shows the active server.
