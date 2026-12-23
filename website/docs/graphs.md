---
title: Graphs
sidebar_label: Graphs
---

# Graphs

Graphs show you when people play things, what they play, and how it's streamed. In Cupertino style, you'll find them under **More**.

Material (left) and Cupertino (right):

![Graphs in Material style with the tabs Media Type, Stream Type, and Play Totals. The icons for the time range and the options are at the top right.](./images/graphs_material.webp)
![The same graphs in Cupertino style.](./images/graphs_cupertino.webp)

## Read a value

Long press a graph, then slide your finger across it. A box shows the exact numbers for each point.

## The graphs

These are the names you'll see with **Play Count** selected. They change to match when you switch to **Play Time**.

### Media Type

These graphs split plays into TV, movies, music, and live TV.

- **Daily Play Count by Media Type**
- **Play Count by Day of the Week**
- **Play Count by Hour of the Day**
- **Play Count by Top 10 Platforms**
- **Play Count by Top 10 Users**

### Stream Type

These graphs split plays into direct play, direct stream, and transcode.

- **Daily Play Count by Stream Type**
- **Daily Concurrent Stream Count By Stream Type** is the most streams that played at the same time each day.
- **Play Count by Source Resolution** uses the resolution of the file on your server.
- **Play Count by Stream Resolution** uses the resolution that was sent to the player.
- **Play Count by Platform Stream Type** shows the top 10 platforms.
- **Play Count by User Stream Type** shows the top 10 users.

### Play Totals

- **Total Play Count for Last 12 Months** shows one bar for each month.

## Change what the graphs show

Tap the calendar icon at the top of the page to set the **Time Range**. Choose **7 Days**, **14 Days**, **30 Days**, or **Custom**, then tap **Save**. You can go past 90 days, but the graphs get hard to read on most screens. **Play Totals** always shows 12 months.

Tap the sliders icon to open **Graph Options**:

- **User** shows one user or **All Users**. You can search the list by name.
- **Y Axis** switches between **Play Count** and **Play Time**. The concurrent streams graph always counts streams.

Tap **Save** to apply them.

The app remembers the time range and the Y axis. The user goes back to **All Users** when you restart the app, or when you switch servers while the Graphs page is open. A dot on the sliders icon means you're looking at one user only.

To load the latest numbers, pull down on the page.

## A graph is empty or looks wrong

If a graph says **No data**, nothing was played in that time range. If you picked one user, try **All Users**.

If the numbers look off, open the same graph in Tautulli with the same time range and user. The app draws whatever Tautulli sends it. If it looks wrong there too, the cause is in Tautulli.

The concurrent streams graph needs a newer Tautulli than the other graphs. See [Requirements](./requirements.md).

Plays by archived users and from archived libraries are left out unless **Settings > Advanced > Show Archived Data** is on. See [Settings](./settings.md#advanced).
