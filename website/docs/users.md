---
title: Users
sidebar_label: Users
---

# Users

This page lists everyone who uses your Plex server. Open a user to see what they play and which players they use. In Cupertino style, you'll find it under **More**.

## The list

Each card shows when the user last streamed, how often they've played something, and for how long. A warning triangle on the picture means the user is no longer on the Plex server.

Material (left) and Cupertino (right):

![The Users list in Material style: cards with a picture, name, last stream, plays, and time. Two pictures have a warning triangle. The icon with the up and down arrows is at the top right.](./images/users_material.webp)
![The same list in Cupertino style. The server name is at the top left.](./images/users_cupertino.webp)

To change the order:

1. Tap the icon with the up and down arrows at the top of the page.
2. Tap **Name** or **Last Streamed**.
3. Tap the same option again to reverse the order.
4. Tap **Save**.

To put whoever streamed most recently first, tap **Last Streamed** twice. The app remembers the order.

### A user is missing

1. In Tautulli, open **Users** and select **Refresh users**.
2. In the app, pull down on the list.

If they still aren't there, they may be deleted or [archived](#archived-users) in Tautulli. Select **Edit mode** on the Users page in Tautulli to see those users too.

## Inside a user

**Stats** has the user's plays and play time for the last 24 hours, 7 days, 30 days, and all time. Under **Player Stats**, you'll find the totals for each player they've used.

**History** has everything the user played. Tap an entry to open its [details](./history.md).

Material (left) and Cupertino (right):

![A user in Material style with the tabs Stats and History. Stats is open and shows plays and time, with Player Stats below. The info icon is at the top right.](./images/user_details_material.webp)
![The same user in Cupertino style, with the info icon at the top right.](./images/user_details_cupertino.webp)

### Username and email

Since v3.6.2, you can tap the info icon at the top of the page to see the **Username** and **Email** that Tautulli has for the user. Long press either one to copy it.

## Archived users

If you've archived a user in Tautulli, they aren't on the Users page in the app, and their plays are left out of History, Statistics, Graphs, and the totals on the Libraries page. You'll still see their streams on Activity.

Since v3.6.2, you can include archived users and libraries by turning on **Settings > Advanced > Show Archived Data**. Archived users then have an archive icon in the list. You'll need a recent version of Tautulli for this, listed in [Requirements](./requirements.md).

## What you can only do in Tautulli

You can't change users in the app. In Tautulli, open **Users** and select **Edit mode** to:

- change the name you see for a user
- archive a user or bring them back
- allow or block guest access to Tautulli
- stop recording a user's history
- delete or restore a user

**Note:** Deleting a user in Tautulli also deletes their history. If you want to keep it, archive them instead.

To give someone access to your libraries or take it away, use Plex.
