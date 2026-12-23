---
title: History
sidebar_label: History
---

# History

History lists everything that's been played on the [active server](./navigation.md#switching-servers), newest first, and loads more as you scroll. The list is sorted by when each play started but shows when it ended, which can make the times look slightly out of order.

Pull down to load new plays, since they don't show up on their own. A stream only appears here after it stops, and is on the [Activity](./activity.md) page until then.

Material (left) and Cupertino (right):

![History in Material style: a list of plays with poster, title, user, and date. The search and filter icons are at the top right.](./images/history_material.webp)
![The same list in Cupertino style. The server name is at the top left.](./images/history_cupertino.webp)

## Filter the list

1. Tap the sliders icon at the top right.
2. To see one person, tap **All Users** and pick a user.
3. Under **Media Type** and **Stream Type**, turn off anything you don't want to see. The stream types are explained under [How a stream is played](./activity.md#stream-types).
4. Tap **Save**.

A dot on the icon means a filter is on. To get rid of all the filters, open the sheet again and tap **Clear Filters**.

The app remembers the media and stream types you picked. The user goes back to **All Users** when you restart the app, or when you switch servers while the History page is open.

## Search

1. Tap the magnifying glass at the top right.
2. Type all or part of a title, user, player, product, platform, or IP address.
3. Press the search, done, or enter key on the keyboard. You won't see any results while you're typing.

Search has a filter of its own, which starts with everything on and isn't saved.

## Watched icons

The circle on each entry shows how close the play came to counting as watched. It fills in quarters, and a full circle means it was watched. Live TV always has a full circle.

You decide what counts as watched in Tautulli, under **Settings > General**. Look for **Movie Watched Percent**, **TV Episode Watched Percent**, and **Music Listened Percent**.

## Open an entry

Tap an entry to see more about the play:

- **Details** has who played it, on what, from where, and when. **Progress** is how far into the item the play got.
- **Stream** has the quality and how the video, audio, container, and subtitles were played. An arrow means Plex changed something: the original is before the arrow, and what the player received is after it. Since v3.6.2.

The buttons at the top right open the user and the [media details](./media.md). The media button is off for live TV. Either button is also off if you came from the page it opens.

Material (left) and Cupertino (right):

![The Stream tab of a history entry in Material style, with rows such as Quality, Video, and Audio. Codec shows EAC3, an arrow, and AAC. At the top right are a person and an info symbol.](./images/history_details_material.webp)
![The same entry in Cupertino style, with the same two buttons at the top right.](./images/history_details_cupertino.webp)

## If something seems to be missing

### A play was never recorded

Tautulli skips movies and episodes that were played for less than 2 minutes. You can change that with **Ignore Interval** in Tautulli, under **Settings > General** (select **Show Advanced** to see it). It also skips any users and libraries that have **Keep history** turned off.

### Two plays show as one

If someone stops partway and picks it up again later, the app shows it as a single entry. It does this even if **Group Play History** is off in Tautulli.

### A user or library has no history

Archived users and libraries are hidden. To include them, turn on [**Show Archived Data**](./settings.md#advanced), and their entries will show up with a box icon. Since v3.6.2.
