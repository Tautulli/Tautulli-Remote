---
title: Libraries
sidebar_label: Libraries
---

# Libraries

This page lists the Plex libraries on your server. Open one to see how much it gets played, what's new in it, and everything it contains.

## The list

Each card shows how many items the library has, how often it's been played, and for how long. Live TV has no item count, and photo libraries have no plays. A warning triangle on the icon means the library is no longer on the Plex server.

Material (left) and Cupertino (right):

![The Libraries list in Material style: cards with an icon, name, number of items, plays, and time. The icon with the up and down arrows is at the top right.](./images/libraries_material.webp)
![The same list in Cupertino style. The server name is at the top left.](./images/libraries_cupertino.webp)

To change the order:

1. Tap the icon with the up and down arrows at the top of the page.
2. Tap **Name**, **Count**, **Time**, or **Plays**. **Count** is the number of items, and **Time** is the total play time.
3. Tap the same option again to reverse the order.
4. Tap **Save**.

A new option always starts from lowest to highest. To put your most played library first, tap **Plays** twice. The app remembers the order.

### A library is missing

1. In Tautulli, open **Libraries** and select **Refresh libraries**.
2. In the app, pull down on the list.

If it still isn't there, it may be deleted or [archived](#archived-libraries) in Tautulli. Select **Edit mode** on the Libraries page in Tautulli to see those libraries too.

## Inside a library

Material (left) and Cupertino (right):

![A movie library in Material style with the tabs Stats, New, History, and Media. Stats is open and shows plays and time.](./images/library_material.webp)
![The same library in Cupertino style.](./images/library_cupertino.webp)

| Tab | What it shows |
| --- | --- |
| **Stats** | Plays and play time for the last 24 hours, 7 days, 30 days, and all time, then the totals for each user. Tap a user to open their [page](./users.md). |
| **New** | Up to 50 of the newest items. |
| **History** | Everything played from this library. |
| **Media** | Everything in the library. Tap an item to open its [details](./media.md). |

A photo library only has the **Media** tab, and Live TV only has **Stats** and **History**.

You can't search a library in the app. If someone has played the item, you can find it with [Search](./history.md#search) on the History page and open its details from there.

## Refreshing a library {#refreshing-a-library}

If something you added to Plex isn't on the **Media** tab, or something you deleted or changed still shows the old way, pull down on the tab.

Tautulli keeps its own list of what's in each library. Pulling down makes it build that list again from Plex, and the app shows **Performing a full refresh of library media**. This can take a while with a large library.

### The refresh times out

If you see [**Connection to server timed out.**](./troubleshooting.md#error_message_timeout), you have two options:

- Choose a longer time in **Settings > Server Timeout**, up to 30 seconds, and pull down again.
- Do the refresh in Tautulli instead. Open the library in Tautulli, select **Media Info**, then **Refresh media info**. When it finishes, turn off the full refresh as described below and pull down in the app.

### Turn off the full refresh

**Settings > Advanced > Library Media Full Refresh** is on by default. With it off, pulling down only loads the list Tautulli already has. That's faster, but recent changes in Plex may not show up.

If a library is open when you change the setting, go back to the list and open it again.

This only affects the **Media** tab. On the other tabs, pulling down loads the latest data from Tautulli.

## Archived libraries

If you've archived a library in Tautulli, it isn't on the Libraries page in the app, and its plays are left out of History, Statistics, Graphs, and the totals on the Users page. Activity and Recently Added still include it.

Since v3.6.2, you can include archived libraries and users by turning on **Settings > Advanced > Show Archived Data**. Archived libraries then have an archive icon in the list. You'll need a recent version of Tautulli for this, listed in [Requirements](./requirements.md).

Archiving a library or bringing it back is done in Tautulli. Open **Libraries**, select **Edit mode**, and use the archive checkbox next to the library.
