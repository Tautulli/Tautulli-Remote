# Demo Mode

Demo mode lets you take store screenshots, record videos, or show the app to someone, using a **real Tautulli server**, without showing anyone's **real information**.

It works like a filter between the app and your server. Every reply from Tautulli passes through it before the app sees it. On the way through, real people become made-up people, real addresses become fake addresses, and anything you name as private is replaced, hidden, or marked as archived. Demo mode can also invent **simulated streams** on the Activity page, so you can show a busy server at any time of day.

Nothing on your Tautulli server or Plex server is changed. Demo mode only changes what the app shows.

This guide covers everything: how to turn it on, every setting, the on-device demo panel, how the random choices are made, ready-to-use recipes, troubleshooting, and how the code fits together.

---

## Contents

1. [Quick start](#1-quick-start)
2. [What demo mode changes, and what it doesn't](#2-what-demo-mode-changes-and-what-it-doesnt)
3. [Turning demo mode on](#3-turning-demo-mode-on)
4. [The settings, one by one](#4-the-settings-one-by-one)
5. [The demo panel](#5-the-demo-panel)
6. [How simulated streams are chosen](#6-how-simulated-streams-are-chosen)
7. [How stand-ins are chosen](#7-how-stand-ins-are-chosen)
8. [Recipes](#8-recipes)
9. [Troubleshooting](#9-troubleshooting)
10. [Limits](#10-limits)
11. [How it works inside](#11-how-it-works-inside)
12. [Privacy rules](#12-privacy-rules)

---

## 1. Quick start

If you just want sanitized screenshots right now:

**Step 1.** Create a file named `demo.private.env` in the root of the repository (the same folder as `pubspec.yaml`). Git already ignores it. It can start empty, or with a few settings:

```dotenv
DEMO_STREAMS=replace
DEMO_STREAM_COUNT=Server One:3;Server Two:2
```

**Step 2.** Run the app with demo mode on:

```bash
flutter run --dart-define=DEMO_DATA=true --dart-define-from-file=demo.private.env
```

**Step 3.** Open the app. Every user is now a "J Doe" (Jana Doe, Jasper Doe, ...). Servers are called Server One, Server Two, and so on. Addresses are fake. The Activity page shows three simulated streams on Server One and two on Server Two.

**Step 4.** To change anything without rebuilding, go to **More → Settings → Data Dump** and tap **Demo Panel** at the top. Change a value, tap **Save**, and go back to the screen you want. It uses the new value the next time it loads or refreshes.

That's all you need to get going. The rest of this guide explains each piece in detail.

---

## 2. What demo mode changes, and what it doesn't

### 2.1 What gets replaced

| Real data | What the app shows in demo mode | Example |
| --- | --- | --- |
| User names (friendly name and username) | A made-up person with a first name starting with J and the last name Doe | `Jana Doe`, username `janadoe` |
| User email addresses | The made-up person's username at example.com | `janadoe@example.com` |
| User profile pictures | A colored square with a white letter, like Plex's default pictures (the app shows it as a circle) | A white **K** on teal |
| Server names | Server One, Server Two, ... in the order of your server list | Your first server is `Server One` |
| Connection addresses in Settings | A fake public or local address, matching the kind of address it replaces | `https://tautulli.example.com` or `http://192.168.1.10:8181` |
| Device tokens and custom header values in Settings | 32 dots | `••••••••••••••••••••••••••••••••` |
| Public IP addresses of streams and plays | An address in `203.0.113.x`, a range reserved for documentation | `203.0.113.12` |
| Local IP addresses | An address in `192.168.1.x` | `192.168.1.23` |
| Locations looked up from an IP address | One of three made-up places | Portland, Oregon / Austin, Texas / Toronto, Ontario |
| Player names (often named after people, like "Jane's iPhone") | The player's platform | `iOS`, `Roku` |
| Live TV channel call signs | `KTRM` | |
| Optimized version titles | `Optimized for Mobile` | |
| Any word or phrase you list in `DEMO_REPLACE` | The stand-in you choose for it | `Smith` → `Parker` |

### 2.2 What gets hidden

| What | Why |
| --- | --- |
| Photo libraries | Personal photos rarely belong in a screenshot. Always hidden. |
| "Other Videos" libraries (a movie library with no metadata agent, which is how Plex makes them) | Home videos rarely belong in a screenshot either. Always hidden. |
| Any row containing a word or phrase you list in `DEMO_HIDE` | You decide. |

When a library is hidden, **everything in it** goes too: its items, its plays in history, its recently added items, and its statistics rows.

### 2.3 What gets marked as archived

Users and libraries whose real names contain a phrase from `DEMO_ARCHIVE` are shown as **archived**, exactly as if they had been archived in Tautulli. They disappear from lists until you turn on **Show Archived Data** (an app setting), and then show up with the archived marker. This is useful for screenshots of the archived-data feature, which otherwise needs a server that really has archived users.

### 2.4 What gets added

With `DEMO_STREAMS` set, the Activity page shows **simulated streams**: made-up sessions that play real items from your server (so titles, posters and progress bars look real), watched by your real users under their stand-in names, on a variety of players. See [section 6](#6-how-simulated-streams-are-chosen).

### 2.5 What stays as it is

- **Media titles, posters, artwork, summaries, cast lists.** These are the content of your libraries and are what screenshots should show. If a title or summary contains something private, add it to `DEMO_REPLACE` or `DEMO_HIDE`.
- **Library names.** Left alone unless you list them in `DEMO_REPLACE` or `DEMO_HIDE`.
- **Numbers.** Play counts, durations, bitrates, statistics and graphs are real.
- **Your servers.** Demo mode never writes anything to Tautulli or Plex, and it doesn't change what the app stores on the device (with one exception: the demo panel's own saved settings, see [5.4](#54-where-saved-values-live-and-how-long-they-last)).

---

## 3. Turning demo mode on

### 3.1 The DEMO_DATA flag

Demo mode is controlled by one build flag, `DEMO_DATA`. It is a **compile-time constant**, which means it is decided when the app is built, not while it runs:

```bash
flutter run --dart-define=DEMO_DATA=true
```

Without `--dart-define=DEMO_DATA=true`, the flag is `false`, and none of demo mode runs: replies aren't touched, no streams are simulated, and the Demo Panel row doesn't appear in Data Dump. Builds made for the stores never pass the flag, so users never see any of this.

You can't turn demo mode on or off from inside a running app. To switch, stop the app and run it again with or without the flag.

### 3.2 The private env file

All the other settings (what to replace, what to hide, how many streams) can come from three places:

1. **An env file**, passed with `--dart-define-from-file=demo.private.env`. This is the usual place.
2. **The command line**, with `--dart-define=NAME=value`. Handy for a one-off change.
3. **The demo panel**, inside the app. Handy for trying things out. See [section 5](#5-the-demo-panel).

The env file is named `demo.private.env` and lives in the root of the repository. **It is git-ignored on purpose**: it holds real names, real library names and real rating keys from your server, and those must never be committed. The repository's `.gitignore` already has the line:

```
demo.private.env
```

You don't need the file at all if you'd rather set everything in the demo panel. Running with just `--dart-define=DEMO_DATA=true` works fine; every setting simply starts out blank.

A complete env file looks like this. Every line is optional.

```dotenv
# Private words. Never commit this file.
DEMO_REPLACE=Smith:Parker,Grandma's Movies:Family Movies
DEMO_HIDE=Home Videos,Vacation
DEMO_ARCHIVE=Old Roommate,Kids TV

# Simulated streams
DEMO_STREAMS=replace
DEMO_STREAM_COUNT=Server One:3;Server Two:2
DEMO_STREAM_TYPES=movie,episode,track
DEMO_STREAM_ITEMS=Server One:12345,,67890;Server Two:555
DEMO_STREAM_SEED=7
```

### 3.3 Env file rules

The file is read by Flutter's build tools, which follow these rules:

- **One setting per line**, written as `NAME=value`.
- **Lines starting with `#` are comments** and are ignored. So are blank lines.
- **Spaces inside a value are fine** without quotes. `DEMO_STREAM_COUNT=Server One:3;Server Two:2` reads as `Server One:3;Server Two:2`.
- **Spaces at the start or end of a line are dropped.**
- **A `#` inside a value can cut it short**, because it can start a comment. If a value contains `#`, wrap the whole value in double quotes: `DEMO_HIDE="Room #2"`.
- **Values can't span several lines.**
- **Double, single, or back quotes around a value are removed.** `DEMO_STREAMS="replace"` is the same as `DEMO_STREAMS=replace`.

### 3.4 Running it

The everyday command:

```bash
flutter run --dart-define=DEMO_DATA=true --dart-define-from-file=demo.private.env
```

On a particular device or simulator (`flutter devices` lists them):

```bash
flutter run -d "iPhone 17 Pro Max" --dart-define=DEMO_DATA=true --dart-define-from-file=demo.private.env
```

With a one-off change on top of the file. If a name appears both in the file and on the command line, **the command line wins**:

```bash
flutter run --dart-define=DEMO_DATA=true --dart-define-from-file=demo.private.env --dart-define=DEMO_STREAMS=overlay
```

A command-line value with spaces or semicolons needs quotes around the whole argument, because the shell would otherwise split it:

```bash
flutter run --dart-define=DEMO_DATA=true "--dart-define=DEMO_STREAM_COUNT=Server One:4;Server Two:1"
```

**Changing the env file needs a new `flutter run`.** Its values are built into the app, so editing the file while the app runs does nothing, and a hot reload or hot restart doesn't pick it up either. Stop the app (`q` in the `flutter run` terminal) and run the command again. Or change the value in the demo panel instead, which needs no rebuild at all.

### 3.5 How to tell demo mode is on

- Users are all named something Doe.
- Your servers are called Server One, Server Two, ...
- **More → Settings → Data Dump** has a **Demo Panel** row at the very top. That row exists only in demo builds.

---

## 4. The settings, one by one

### 4.1 Summary

| Setting | Panel label | What it does | Format | Default when blank |
| --- | --- | --- | --- | --- |
| `DEMO_DATA` | (none) | Turns demo mode on | `true` | Off |
| `DEMO_REPLACE` | Replace | Swaps words anywhere in replies | `Real:Stand-in,Real:Stand-in` | Nothing replaced |
| `DEMO_HIDE` | Hide | Drops rows that contain a phrase | `Phrase,Phrase` | Only photo and Other Videos libraries hidden |
| `DEMO_ARCHIVE` | Archive | Shows users and libraries as archived | `Name,Name` | Nothing archived |
| `DEMO_STREAMS` | Mode | Turns simulated streams on | `overlay` or `replace` | Off |
| `DEMO_STREAM_COUNT` | Count | Simulated streams per server | `Server One:3;Server Two:2` | 3 per server |
| `DEMO_STREAM_TYPES` | Types | Which media types to simulate | `movie,episode,track` | All three |
| `DEMO_STREAM_ITEMS` | Items | Picks the exact items to play | `Server One:12345,,67890` | Random recent plays |
| `DEMO_STREAM_SEED` | Seed | Makes random picks repeatable | A whole number | New picks each time |

`DEMO_DATA` can only be set when building. Every other setting can be set in the env file, on the command line, or in the demo panel.

### 4.2 DEMO_REPLACE

**What it does:** finds words or phrases anywhere in Tautulli's replies and replaces them with a stand-in you choose. It looks inside every piece of text: library names, titles, summaries, collection names, everything.

**Format:** pairs of `real:stand-in`, separated by commas.

```dotenv
DEMO_REPLACE=Smith:Parker
DEMO_REPLACE=Smith:Parker,Grandma's Movies:Family Movies,Cabin:Lake House
```

**How matching works:**

- **Case doesn't matter when matching.** `Smith` also finds `SMITH` and `smith`.
- **The stand-in is used exactly as you write it.** `smith`, `Smith` and `SMITH` all become `Parker`.
- **It matches inside words too.** `Smith` also changes `Smithson` to `Parkerson`. Choose phrases long enough not to catch unrelated words.
- **Longer phrases are tried first.** With `Smith:Parker,Smith Family:Our Family`, the text `Smith Family Movies` becomes `Our Family Movies`, not `Parker Family Movies`.
- **The real phrase can't contain a comma or a colon.** Commas separate pairs, and the first colon separates the real phrase from its stand-in. The stand-in may contain colons.
- Spaces around each phrase are trimmed.

**Example.** Your movie library is called `Smith Family Movies`, and a home video's title mentions `Smith`:

```dotenv
DEMO_REPLACE=Smith:Parker
```

The library now reads `Parker Family Movies`, and the title reads with `Parker` too.

**When to use it rather than DEMO_HIDE:** use `DEMO_REPLACE` when the thing should still appear, just with a different name. Use `DEMO_HIDE` when it shouldn't appear at all.

### 4.3 DEMO_HIDE

**What it does:** drops every row that contains one of your phrases. A row is one item in a list: one play in History, one library, one user, one recently added item, one statistics entry, and so on.

**Format:** phrases separated by commas.

```dotenv
DEMO_HIDE=Home Videos
DEMO_HIDE=Home Videos,Vacation,Birthday Party
```

**How matching works:**

- **Case doesn't matter.** `home videos` hides `Home Videos`.
- **It matches inside text.** A row is hidden if **any** of its text values contains the phrase anywhere. `DEMO_HIDE=Party` hides a movie called `Party Monster` and any row whose summary mentions a party. Short phrases hide far more than you might expect; a phrase like `an` would hide almost everything.
- **Hiding a library hides its contents.** When a phrase matches a library's name, the whole library goes, along with every item from it, even in replies that don't name the library (such as History). This happens because demo mode remembers the library's id and drops every row that carries it.

**Built in, always on:** photo libraries and "Other Videos" libraries are hidden even when `DEMO_HIDE` is blank.

**Example.** You have a TV library called `Kids Shows` you'd rather leave out, and a movie called `Our Wedding`:

```dotenv
DEMO_HIDE=Kids Shows,Our Wedding
```

`Kids Shows` disappears from Libraries, and its episodes disappear from History, Recently Added and Statistics. `Our Wedding` disappears wherever it appears.

### 4.4 DEMO_ARCHIVE

**What it does:** shows users and libraries as **archived**, as if you had archived them in Tautulli. Archived data is left out of lists unless **Show Archived Data** is on in the app's settings. With it on, they come back with the archived marker.

**Format:** names or parts of names, separated by commas. These are matched against the **real** user names and library names (not the J Doe stand-ins), so this setting usually holds private names and belongs in the private env file.

```dotenv
DEMO_ARCHIVE=Old Roommate
DEMO_ARCHIVE=Old Roommate,Kids TV
```

**How matching works:**

- **Case doesn't matter, and it matches inside names.** `room` archives a user named `Old Roommate`, and also a library named `Living Room Movies`.
- **For users, it checks the friendly name, or the username when there's no friendly name.**
- **For libraries, it checks the library's name.**
- An archived user's plays and an archived library's items are archived along with them, so they leave History, Statistics and the other lists too, exactly as Tautulli does it.

**Example.** You want a screenshot of the Users page with Show Archived Data on, showing one archived user:

```dotenv
DEMO_ARCHIVE=Old Roommate
```

With Show Archived Data **off**, that user isn't in the list. With it **on**, they appear (as a J Doe stand-in) with the archived marker.

### 4.5 DEMO_STREAMS

**What it does:** turns on simulated streams on the Activity page.

**Values:**

| Value | What the Activity page shows |
| --- | --- |
| *(blank)* | Only real streams. Simulated streams are off. |
| `overlay` | Your real streams, **plus** the simulated ones after them. |
| `replace` | **Only** the simulated streams. Real streams are not shown. |

`replace` is the one for screenshots: you get exactly the streams you configured, every time, whatever is really playing. `overlay` is useful for checking how the page looks with a mix.

The value must be written in lowercase. `Replace` or `REPLACE` counts as off.

The mode applies to every server in the app. To treat servers differently, see [7.3](#73-when-the-settings-and-the-app-have-different-servers).

**Example:**

```dotenv
DEMO_STREAMS=replace
```

The summary card at the top of each server on the Activity page counts the simulated streams, so it always matches what's shown below it.

### 4.6 DEMO_STREAM_COUNT

**What it does:** sets how many simulated streams each server gets.

**Format:** `Server name:number`, with servers separated by semicolons. The server names are the **stand-in names** (Server One, Server Two, ...), not your real server names. That keeps real names out of this setting, and it means the setting refers to the servers by their place in your server list.

```dotenv
DEMO_STREAM_COUNT=Server One:3
DEMO_STREAM_COUNT=Server One:3;Server Two:2
DEMO_STREAM_COUNT=Server One:5;Server Two:0;Server Three:1
```

**Details:**

- **Any server not listed gets 3.**
- **`0` means none.** With `DEMO_STREAMS=replace`, a server with a count of `0` shows no streams at all, which is a quick way to get an empty Activity page for one server.
- **Names must match exactly,** capitals included. `server one:3` does nothing, and that server gets the default of 3. Spaces around the name and number are fine.
- **A number that isn't a number** (`Server One:three`) is ignored, and the server gets 3.
- **A server can show fewer streams than its count** when its history doesn't have enough recent plays to choose from. See [6.4](#64-when-you-get-fewer-streams-than-you-asked-for).

### 4.7 DEMO_STREAM_TYPES

**What it does:** limits which kinds of media the simulated streams play.

**Format:** any of `movie`, `episode` and `track`, separated by commas. `track` is music (and anything else Plex stores as tracks, such as audiobooks in a music library).

```dotenv
DEMO_STREAM_TYPES=movie
DEMO_STREAM_TYPES=movie,episode
DEMO_STREAM_TYPES=movie,episode,track
```

**Details:**

- **Blank means all three.**
- **Case doesn't matter.** `Movie,Episode` works.
- **One of each type comes first.** When a server's count is at least the number of types, its streams include at least one of each type. With `movie,episode,track` and a count of 3, you get one movie, one episode and one track. With a count of 5, you get one of each plus two more of any type. With a count of 2, you get two of the three types, chosen at random.
- **Unknown words are ignored.** `movie,show` acts like `movie`, because there is no `show` type (TV is `episode`). If nothing in the list is a known type, there are no simulated streams.

### 4.8 DEMO_STREAM_ITEMS

**What it does:** picks the exact items that simulated streams play, instead of random ones. Use it when a screenshot needs a particular movie or episode on screen.

**Format:** `Server name:rating keys`, with servers separated by semicolons and rating keys separated by commas. Each comma-separated place is one stream, in order. **An empty place keeps the random pick** for that stream.

```dotenv
# Server One's first stream plays item 12345; the rest are random
DEMO_STREAM_ITEMS=Server One:12345

# Server One's first stream plays 12345, its second is random, its third plays 67890
DEMO_STREAM_ITEMS=Server One:12345,,67890

# Items on two servers
DEMO_STREAM_ITEMS=Server One:12345,,67890;Server Two:555
```

**What a rating key is:** Plex's id number for an item. To find one:

- **In Tautulli's web interface**, open the item's page. The address ends with `rating_key=12345`.
- **In Plex Web**, open the item. The address contains `metadata%2F12345`; the number after it is the rating key.

**Details:**

- **Only movies, episodes and tracks can play.** A rating key for a show, season, album or artist doesn't work: that stream falls back to a random pick, and debug builds print `DEMO_DATA: 12345 is not the rating key of a movie, episode or track` in the `flutter run` output.
- **Items beyond the count are ignored.** With a count of 2, a third rating key is never used. Raise the count to use it.
- **A chosen item decides its own media type.** If you choose a movie for a place that was going to be music, it plays the movie anyway. But the **player** still comes from that place's setup (see [6.3](#63-the-nine-stream-setups)), so a chosen movie can end up "playing in Plexamp". If that happens, try a different `DEMO_STREAM_SEED`, or change `DEMO_STREAM_TYPES` so that every setup is of the item's type.
- **Random picks never repeat a chosen item,** so the same movie won't show up twice.
- **The user watching a chosen item** is someone who recently played something of the same type.
- Rating keys come from your server, so this setting belongs in the private env file.

### 4.9 DEMO_STREAM_SEED

**What it does:** makes the random choices repeat. Normally the setups and items are picked anew every time the simulated streams are built. With a seed, the same seed gives the same picks, so you can retake a screenshot next week and get the same Activity page.

**Format:** a whole number. `0` or blank means "no seed": new picks each time.

```dotenv
DEMO_STREAM_SEED=7
```

**Details:**

- **Each server gets different picks from the same seed,** because the server's stand-in name is mixed into it. Server One and Server Two don't mirror each other.
- **The seed fixes the choices, not the history.** Items are picked from the server's **last 100 plays** of each type. When someone watches something new, that list changes, and so can the picks, even with the same seed. To pin an item down for good, use `DEMO_STREAM_ITEMS`.
- **Changing other settings changes the picks.** A different count, list of types, or set of hidden phrases gives different results from the same seed.
- **Trying seeds is the easiest way to shop for a nice-looking Activity page.** Set a seed in the demo panel, save, look at Activity, and repeat with 1, 2, 3, ... until you like one. Then copy it to your env file.
- Seeds also changed meaning once already: a code change in December 2026 (one of each type first) gave every seed new picks. Expect that again if the picking rules change.

---

## 5. The demo panel

The demo panel is a page inside the app for changing every demo setting (except `DEMO_DATA`) without rebuilding. It is built in both app styles, Material and Cupertino, and has the same fields in each.

### 5.1 Opening it

**More → Settings → Data Dump → Demo Panel** (the first row, above the sensitive-data warning).

The row only exists in demo builds. If you don't see it, the app wasn't run with `--dart-define=DEMO_DATA=true`.

### 5.2 What's on it

```
Demo Panel                                  Save
─────────────────────────────────────────────────
Sanitizing
  Replace   Smith:Parker
  Hide      Home Videos
  Archive   Old Roommate

Simulated Streams
  Mode      [ Off | Overlay | Replace ]
  Count     Server One:3;Server Two:2
  Types     movie,episode,track
  Items     Server One:12345,,67890
  Seed      7

  Copy As Env File
  Reset To Env File
```

- **Each field starts out with the value the app was built with**, from the env file or the command line, or with a value you saved earlier.
- **Empty fields show an example of the format** in grey. In the Material style the example appears when you tap into the field.
- **Mode** is a three-way switch for `DEMO_STREAMS`: Off (blank), Overlay or Replace.
- The panel's text is in English only. It's a developer tool that store builds never show, so it isn't translated.

### 5.3 Saving

Tap **Save** in the top-right corner. A message confirms: "Saved. Screens use it when they next load or refresh."

What happens on Save:

1. The panel works out which values differ from the build's values, and stores only those on the device.
2. Demo mode starts over with the new settings: new stand-ins are worked out (they come out the same as before for the same data, see [section 7](#7-how-stand-ins-are-chosen)), and simulated streams are thrown away so they can be built again.
3. **Nothing on screen changes immediately.** Each screen uses the new settings the next time it asks Tautulli for data. Go back to the screen and pull down to refresh, or switch tabs and come back.

**No relaunch and no rebuild needed.**

**To blank out a value the build set,** clear the field and save. The empty value is stored, and it wins over the build's value. For example, if your env file has `DEMO_HIDE=Home Videos` and you clear the Hide field and save, nothing is hidden until you reset.

**If you leave without saving,** your edits are dropped. The next time you open the panel, it shows the saved values again.

### 5.4 Where saved values live and how long they last

Saved values are kept in the app's own preferences on that device, under the key `demo_settings`, as a small JSON object holding only the values that differ from the build. For example:

```json
{"DEMO_STREAM_COUNT":"Server One:1;Server Two:1","DEMO_STREAM_TYPES":"episode"}
```

They last:

- **Through closing and reopening the app.**
- **Through hot restarts and new `flutter run` builds.** This is the one to watch out for: see the box below.
- **Until you tap Reset To Env File, or delete the app.**

They're **only on that one device or simulator.** Another simulator doesn't see them.

> **Watch out: saved values beat the env file.** If you save Count in the panel, then later edit `DEMO_STREAM_COUNT` in the env file and rebuild, the app still uses the panel's saved Count. The panel always wins until you reset it. When the env file seems to be ignored, this is almost always why. Open the panel and tap **Reset To Env File**.

Builds without `DEMO_DATA=true` never read the saved values, so they can't leak into normal use.

### 5.5 Copy As Env File

Tap **Copy As Env File** to copy every field, as env file lines, to the clipboard. The message says "Copied as an env file". For example:

```dotenv
DEMO_REPLACE=Smith:Parker
DEMO_STREAMS=replace
DEMO_STREAM_COUNT=Server One:1;Server Two:1
DEMO_STREAM_TYPES=episode
```

Details:

- It copies **what's in the fields right now**, including edits you haven't saved yet.
- Blank fields are left out.
- The lines are in the same order as the settings in this guide.

The intended workflow: experiment in the panel until a screen looks right, copy, then paste into `demo.private.env` so the setup is kept for good, and can be used on other devices.

On a simulator, the copied text is on the simulator's clipboard. Read it on the Mac with:

```bash
xcrun simctl pbpaste booted
```

The copied text includes your private words. Paste it only into `demo.private.env`, never into a file that gets committed, an issue, or a chat.

### 5.6 Reset To Env File

Tap **Reset To Env File** to delete every saved value from the device. The fields go back to the build's values, demo mode starts over with them, and the message says "Back to the env file". There's no confirmation, but nothing is lost that you can't type again, and your env file is never touched.

### 5.7 Which value wins

For each setting, the app uses the first of these that has a value:

```
1. A value saved in the demo panel on this device     ← wins
2. A --dart-define on the flutter run command line
3. A line in the env file (--dart-define-from-file)
4. The built-in default                               ← used when nothing else is set
```

Steps 2 and 3 are both "the build's values". The panel can't tell them apart, and its Reset button goes back to whichever of them applied.

---

## 6. How simulated streams are chosen

### 6.1 The short version

Each server gets a list of **stream setups** (a player, a quality, paused or playing, how far along), drawn at random from nine built-in setups, filtered to the media types you allow, with one of each type first. Each setup is then given an **item** (the movie, episode or track it plays), either the one you chose in `DEMO_STREAM_ITEMS` or a random one from the server's recent history, and a **user**, someone who really played that kind of media recently. The item's real details are fetched from Tautulli, so titles, posters, years and durations are real.

### 6.2 The long version, with an example

Say the settings are:

```dotenv
DEMO_STREAMS=replace
DEMO_STREAM_COUNT=Server One:4
DEMO_STREAM_TYPES=movie,episode,track
DEMO_STREAM_ITEMS=Server One:,98765
```

The first time the Activity page loads Server One, demo mode does this:

**Step 1: Filter the setups by type.** All nine setups are movies, episodes or tracks, so all nine stay. (With `DEMO_STREAM_TYPES=movie`, only the four movie setups would stay.)

**Step 2: Shuffle them.** Randomly, or in a repeatable order when `DEMO_STREAM_SEED` is set.

**Step 3: Put one of each type first.** The first movie setup in the shuffled list, the first episode setup and the first track setup move to the front, in the order they came. The rest follow in their shuffled order:

```
Roku movie, Chrome episode, Plexamp Android track, | Xbox movie, iOS episode, Samsung movie, ...
```

**Step 4: Take as many as the count.** The count is 4, so the first four are used: one of each type plus one extra (the Xbox movie). With a count larger than nine, the list starts over from the top, so setups repeat (with different items).

**Step 5: Shuffle those four.** So the types don't always appear in the same order on screen:

```
1. Plexamp Android track
2. Xbox movie
3. Roku movie
4. Chrome episode
```

**Step 6: Look up chosen items.** `DEMO_STREAM_ITEMS=Server One:,98765` leaves place 1 empty and puts item `98765` in place 2. Demo mode asks Tautulli for item 98765's details. Say it's an episode: place 2 now plays that episode, even though place 2's setup (the Xbox) was drawn as a movie setup. The Xbox setup's player, state and quality are kept.

**Step 7: Fetch recent history.** For each media type still needed (tracks, movies and episodes here), demo mode fetches the server's last 100 plays of that type. It leaves out plays of live TV, plays that are hidden, and plays by archived users or from archived libraries. Then it shuffles them.

**Step 8: Give every place an item and a user.**

- Place 1 (track, no chosen item): the first recent track play that hasn't been used yet, preferably by a user who isn't watching anything else yet. That play's item and user are used.
- Place 2 (chosen episode): a user who recently played an episode, preferably one not already used.
- Place 3 (movie): a recent movie that isn't already playing, preferably with a new user.
- Place 4 (episode): likewise.

**Step 9: Build the sessions.** Each one gets its item's real details (title, poster, year, duration, codecs, resolution) and its setup's details (player, playing or paused, direct play or transcode, local or remote, subtitles). The user's real name is then replaced by their stand-in like everywhere else.

**Step 10: Keep them.** The four sessions are kept for as long as the settings don't change. Every time Activity refreshes, the same four come back, with playing ones moved forward by the time that has passed, so progress bars advance naturally. A stream that reaches the end of its item starts over from the beginning. Paused and buffering streams don't move.

The streams are built again from scratch when you save in the demo panel, reset it, or restart the app.

### 6.3 The nine stream setups

These live in `demoStreams` in `demo_scenario.dart`.

| # | Type | Player | App shown | State | Starts at | Quality | Network | Extras |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | movie | tvOS | Plex for Apple TV | Playing | 30% | Direct Play | Local | |
| 2 | movie | Roku | Plex for Roku | Buffering | 5% | Transcode to 1080p, 8 Mbps | Remote | |
| 3 | movie | Tizen (Samsung TV) | Plex for Samsung | Playing | 64% | Direct Play | Local | |
| 4 | movie | Xbox | Plex for Xbox | Paused | 27% | Direct Stream | Remote | |
| 5 | episode | Android | Plex for Android (Mobile) | Playing | 18% | Transcode to 720p, 4 Mbps | Remote | Hardware transcoding, burned-in subtitles |
| 6 | episode | Chrome | Plex Web | Paused | 71% | Direct Stream | Remote | |
| 7 | episode | iOS | Plex for iOS | Playing | 52% | Direct Play | Remote | |
| 8 | track | iOS | Plexamp | Playing | 30% | Direct Play | Local | |
| 9 | track | Android | Plexamp | Playing | 60% | Transcode to 320 kbps | Remote | |

"Starts at" is how far into the item the stream is when it's first built. Local streams get a `192.168.1.x` address; remote streams get a public address that demo mode then swaps for a documentation address with a made-up location, like any other.

### 6.4 When you get fewer streams than you asked for

A place is skipped (and the server shows fewer streams) when there's nothing to fill it with:

- **Not enough recent plays.** Each place without a chosen item needs a recent play of its type whose item isn't already playing. A server with only two recent music plays can't fill three music places.
- **Everything recent is hidden or archived.** Hidden and archived plays aren't used.
- **The item can't be loaded.** If Tautulli can't return details for a picked item (it was deleted from Plex, for example), that place is dropped.

Raising the count, allowing more types, or choosing items with `DEMO_STREAM_ITEMS` all help.

### 6.5 Stopping a simulated stream

The app's **Terminate** action works on simulated streams. The stream disappears and the app reports success, without anything being sent to your server. It stays gone until the streams are built again (next Save, Reset, or app restart). Terminating a **real** stream in overlay mode still really stops it on your server, as it always does.

### 6.6 What simulated streams don't affect

Simulated streams exist only on the Activity page. They don't appear in History, Statistics, Graphs, user pages or anywhere else, and they aren't sent to Tautulli.

---

## 7. How stand-ins are chosen

### 7.1 People

Every user becomes a made-up person: a first name starting with J from a list of 72 (John, Jane, Jack, Julia, ...), and the last name Doe.

**The same real user is always the same stand-in.** Before the first reply from a server is shown, demo mode fetches that server's full user list (archived users included) and hands out stand-ins in the **alphabetical order of the real names**, spread out across the alphabetical list of J names. So:

- **A list sorted by name stays sorted the same way.** If Alice comes before Bob in real life, Alice's stand-in comes before Bob's.
- **It doesn't depend on which screen you open first.** The stand-ins are decided up front, not as users happen to appear.
- **They repeat from launch to launch,** as long as the server's users don't change. Adding or removing a user can shift who gets which name.
- **They're the same everywhere in the app:** Activity, History, Users, Statistics, a user's own pages.

Each stand-in also gets:

- **A username**: the name in lowercase without spaces (`janadoe`).
- **An email address**: the username at example.com (`janadoe@example.com`).
- **A profile picture**: a white letter on one of 13 colors. The letter and color are picked from the user's id, so they also repeat, but the letter is random rather than the person's initial, like Plex's own default pictures. These pictures are drawn by the app itself and served from a tiny web server inside the app, so they load like real pictures and tint cards the same way.

With more than 72 users, names start again with a number: `Jana Doe 2`.

### 7.2 Servers

Servers are named by their place in the app's server list (**Settings → Servers**): the first is `Server One`, then `Server Two`, `Server Three`, `Server Four`, `Server Five`, and after that `Server 6`, `Server 7`, and so on. Reordering your servers changes which server is which, and so which one `DEMO_STREAM_COUNT` and `DEMO_STREAM_ITEMS` refer to. Deleting a server renumbers the ones after it.

On the server settings pages, connection addresses are shown as `https://tautulli.example.com` (for a public address) or `http://192.168.1.10:8181` (for a local one), and device tokens and custom header values are shown as dots. Those are only changed on screen; the real values are still stored and used to connect.

### 7.3 When the settings and the app have different servers

The settings that name servers, `DEMO_STREAM_COUNT` and `DEMO_STREAM_ITEMS`, use stand-in names, and stand-in names come from the app's server list. Nothing checks that the two agree, so here's what happens when they don't:

**The settings name more servers than the app has.** Entries for servers that don't exist are never looked up. There's no error, and nothing is printed in the `flutter run` output. With one server and these settings:

```dotenv
DEMO_STREAM_COUNT=Server One:3;Server Two:2
```

the one server shows three streams, and `Server Two:2` does nothing.

**The app has more servers than the settings name.** A server the settings don't mention gets the default of 3 streams, with random items from its own history.

**The stream mode is for every server.** `DEMO_STREAMS` is one setting for the whole app, so with `replace`, every server's real streams are swapped for simulated ones, including servers the settings don't mention. To choose what a second server shows, give it its own entry:

| You want the second server to… | Set |
| --- | --- |
| Show a different number of simulated streams | `DEMO_STREAM_COUNT=Server One:3;Server Two:1` |
| Show nothing on Activity | `DEMO_STREAM_COUNT=Server One:3;Server Two:0` with `DEMO_STREAMS=replace` |
| Show only its real streams | `DEMO_STREAM_COUNT=Server One:3;Server Two:0` with `DEMO_STREAMS=overlay` |

The last row has a trade-off: with `overlay`, Server One shows its real streams too, next to its simulated ones. There's no way to have `replace` on one server and real streams on another.

**A lone server is always Server One.** Deleting a server renumbers the ones after it, so whichever server is left is first. If your one server is the one you set up as Server Two, it now gets Server One's settings, including Server One's rating keys from `DEMO_STREAM_ITEMS`. Rating keys belong to one Plex server, so on another server:

- a key that doesn't exist falls back to a random pick, and debug builds print `DEMO_DATA: 12345 is not the rating key of a movie, episode or track`;
- a key that happens to exist plays whatever item has that number there, which has nothing to do with the one you chose.

When you change which servers are in the app, look over `DEMO_STREAM_COUNT` and `DEMO_STREAM_ITEMS` too.

**`DEMO_REPLACE`, `DEMO_HIDE` and `DEMO_ARCHIVE` aren't per server.** They apply to every server in the app, however many there are.

**No servers at all.** Demo mode never runs, because it only acts on the app's calls to a server, and there are none. Every screen shows the usual no-server state. The Demo Panel row is still in Data Dump, because the flag is set when the app is built: you can edit and save there, and the saved values wait until a server is added.

**Adding a server in a demo build.** Registration (the setup wizard, or adding a server in Settings) talks to the server without demo mode. The screens around it still show stand-ins: the new server appears as Server One (or the next number) in the server list, and from its first API call on, its replies are sanitized. Its real name does go into the app's log, though; see [section 10](#10-limits).

### 7.4 IP addresses and locations

- A **public** IP address becomes the next free address in `203.0.113.10` to `203.0.113.249`. That range is reserved for documentation, so it can never be anyone's real address.
- A **local** IP address becomes the next free address in `192.168.1.20` to `192.168.1.249`.
- The **same real address always gets the same stand-in** while the app runs, so a user's plays from one place keep matching.
- When the app looks up where an address is, the answer is made up: Portland, Oregon; Austin, Texas; or Toronto, Ontario, chosen from the stand-in address. Your server is never asked to look up a fake address.

### 7.5 Players and other names

- **Player names** become the player's platform (`iOS`, `Android`, `Roku`), because people often name players after themselves ("Jane's iPhone").
- **Live TV channel call signs** become `KTRM`.
- **Optimized version titles** become `Optimized for Mobile`.

---

## 8. Recipes

Each recipe shows the env file lines. The same values can go in the demo panel instead.

### 8.1 Plain sanitized screenshots, no simulated streams

```dotenv
DEMO_REPLACE=Smith:Parker
```

People, servers and addresses are disguised; Activity shows whatever is really playing.

### 8.2 A busy Activity page

```dotenv
DEMO_STREAMS=replace
DEMO_STREAM_COUNT=Server One:4;Server Two:2
```

Server One shows four streams and Server Two shows two, a mix of movies, episodes and music, whatever is really playing.

### 8.3 One of each kind of media

```dotenv
DEMO_STREAMS=replace
DEMO_STREAM_COUNT=Server One:3
DEMO_STREAM_TYPES=movie,episode,track
```

Server One shows exactly one movie, one episode and one track, in a random order.

### 8.4 TV and movies only

```dotenv
DEMO_STREAMS=replace
DEMO_STREAM_TYPES=movie,episode
```

### 8.5 A particular movie front and center

Find the movie's rating key (see [4.8](#48-demo_stream_items)), then:

```dotenv
DEMO_STREAMS=replace
DEMO_STREAM_COUNT=Server One:3
DEMO_STREAM_TYPES=movie,episode
DEMO_STREAM_ITEMS=Server One:12345
```

The movie plays in the first place. If it lands on a setup you don't like, try a few seeds:

```dotenv
DEMO_STREAM_SEED=4
```

### 8.6 The same screenshot next month

Pin everything down:

```dotenv
DEMO_STREAMS=replace
DEMO_STREAM_COUNT=Server One:3;Server Two:2
DEMO_STREAM_TYPES=movie,episode,track
DEMO_STREAM_ITEMS=Server One:12345,23456,34567;Server Two:45678,56789
DEMO_STREAM_SEED=7
```

With every place given an item and a fixed seed, the streams don't depend on what was watched recently. The users can still change, because they're chosen from recent plays.

### 8.7 One server busy, the other idle

```dotenv
DEMO_STREAMS=replace
DEMO_STREAM_COUNT=Server One:4;Server Two:0
```

### 8.8 Real streams with simulated ones added

```dotenv
DEMO_STREAMS=overlay
DEMO_STREAM_COUNT=Server One:2
```

Handy for checking layouts with many streams. Real streams are still sanitized, but show whatever is really playing, so it's less predictable for screenshots.

### 8.9 Showing off archived data

```dotenv
DEMO_ARCHIVE=Old Roommate,Kids TV
```

Turn **Show Archived Data** on in the app's settings, then visit Users and Libraries. The matched user and library appear with the archived marker. Turn it off and they're gone.

### 8.10 Keeping a library out of every screenshot

```dotenv
DEMO_HIDE=Kids Shows
```

### 8.11 Renaming a library that has a family name in it

```dotenv
DEMO_REPLACE=Smith Family Movies:Movies,Smith Family TV:TV Shows
```

### 8.12 Trying things out on the device, then keeping them

1. Run the app with your current env file.
2. Open **Data Dump → Demo Panel**, change values, tap **Save**, look at the screen, and repeat until it looks right.
3. Tap **Copy As Env File**.
4. On a simulator, run `xcrun simctl pbpaste booted` on the Mac to get the text.
5. Paste it into `demo.private.env`, replacing the old lines.
6. Back in the panel, tap **Reset To Env File**, so the next build uses the file rather than the panel.

---

## 9. Troubleshooting

### There's no Demo Panel row in Data Dump

The app wasn't built with demo mode. Run it again with `--dart-define=DEMO_DATA=true`.

### I changed the env file and nothing changed

Two possible reasons:

1. **The app wasn't rebuilt.** Env file values are built in. Hot reload and hot restart don't read the file again. Stop the app and run `flutter run ...` again.
2. **A value saved in the demo panel is winning.** Open the demo panel and tap **Reset To Env File**. See [5.4](#54-where-saved-values-live-and-how-long-they-last).

### I saved in the demo panel and the screen didn't change

Screens use the new values the next time they load. Pull down to refresh, or go to another tab and back.

### The Activity page shows no simulated streams

Check, in order:

1. **Mode** is Overlay or Replace (and in the env file, it's lowercase: `replace`).
2. **Count** for that server isn't `0`, and the server name is spelled exactly like the stand-in (`Server One`, capital S and O).
3. **Types** has at least one of `movie`, `episode`, `track`, spelled correctly.
4. **The server has recent plays** of those types that aren't hidden or archived. Try allowing more types.
5. **Pull down to refresh** the Activity page.

### A media type I allowed doesn't show up

- **The count is smaller than the number of types.** With three types and a count of 2, one type is left out. Raise the count.
- **There are no recent plays of that type** (among the last 100 plays of that type, after hidden and archived plays are removed).
- **A chosen item took its place.** An item from `DEMO_STREAM_ITEMS` plays its own type, which can push out the type that place was drawn for.

### The music stream is an audiobook

Audiobooks stored in a music library are tracks, just like songs. Hide that library with `DEMO_HIDE`, or choose a song with `DEMO_STREAM_ITEMS`.

### A chosen movie is "playing in Plexamp"

The movie landed in a place that was drawn as a music setup. Change `DEMO_STREAM_SEED` until it lands on a video player, or limit `DEMO_STREAM_TYPES` to video types.

### The simulated streams never change

That's by design while the settings stay the same: they're built once and kept. Save in the demo panel (even with no changes) or restart the app to get new ones. If a seed is set, you'll get the same picks again; clear the seed or change it.

### Someone's stand-in name changed since last time

Stand-ins are handed out in the alphabetical order of the server's real users. Adding or removing a user on the server shifts the names after it.

### A real name or word still shows up somewhere

1. **Look at the `flutter run` output.** Debug builds check every reply after it's been sanitized, and print a line like this when a real user name, or a word from `DEMO_REPLACE`, is still in it:

   ```
   DEMO_DATA: get_history still has real values at [.data[3].title]
   ```

   The path tells you where (here, the title of the fourth row of a History reply). The line never prints the value itself.

2. **Add the word to `DEMO_REPLACE` or `DEMO_HIDE`.**

3. **Check whether the screen gets its text from a reply at all.** Some screens show values the app has stored itself. See [section 10](#10-limits).

### The first load of a server is slow or times out

Before the first reply from each server, demo mode fetches the server's full user and library lists, and the Activity page's first load also fetches recent history and item details for the simulated streams. On a slow server this can push the first load past the app's timeout. Refresh; later loads reuse what was fetched.

---

## 10. Limits

Demo mode only changes **replies to the app's API calls**, plus a handful of values on the server settings pages. Some things are outside its reach:

- **The Data Dump page shows some real values,** such as the real server name. That page is meant for support requests and is already marked as sensitive. Don't use it in screenshots.
- **The Logs page (Settings → Logs) shows real server names.** The app writes log lines such as "Added server '…'" with the real name, and demo mode doesn't change the log. Don't use it in screenshots either.
- **Push notifications** arrive through the notification relay, not through the API calls demo mode sees, so they show real names.
- **Server details the app stores** (from Tautulli's server info reply) pass through untouched, because sanitized values would be saved into the app's database. The server settings pages disguise the stored names, addresses and tokens on screen instead.
- **Adding a server** (registration and the setup wizard) talks to the server directly, without demo mode.
- **Artwork is real.** Posters and backgrounds come straight from Plex. Text that's part of an image can't be changed. Photo libraries are hidden for this reason.
- **Graphs still count users and libraries archived with `DEMO_ARCHIVE`.** Tautulli's graphs come back as totals, with no rows for demo mode to remove.
- **Numbers are real,** including play counts and watch times, so they still describe your server.
- **Simulated streams are Activity-only** (see [6.6](#66-what-simulated-streams-dont-affect)).
- **Matching is by text.** `DEMO_REPLACE` and `DEMO_HIDE` look for your phrases inside text, so a phrase that's too short catches unrelated things, and a misspelled one catches nothing.

---

## 11. How it works inside

This section is for changing or extending demo mode.

### 11.1 The path of a request

```
Screen asks for data
        │
        ▼
TautulliConnectionAdapter.call()          lib/core/api/tautulli_connection_adapter.dart
        │  builds a new HTTP client for this call;
        │  in demo builds, wraps it in a DemoClient
        ▼
DemoClient.send()                         demo_client.dart
        │
        ├─ terminate_session for a simulated stream?  → answers "success" itself
        ├─ a command that passes through?             → sent to the server untouched
        ├─ get_geoip_lookup?                          → answers with a made-up place
        │
        ├─ first request for this server?  → fetches users and libraries (archived included)
        │                                    so stand-ins are handed out in a fixed order,
        │                                    and starts the avatar server
        │
        ├─ sends the real request to Tautulli
        │
        ├─ get_activity?  → DemoStreams.apply() adds or swaps in simulated sessions
        │
        ├─ DemoSanitizer.process()  → drops hidden rows (and archived rows, when the
        │                             command leaves archived data out), swaps people,
        │                             addresses, players and DEMO_REPLACE words
        │
        ├─ debug builds: DemoSanitizer.leaks() prints where real values remain
        │
        ▼
The tautulli package parses the rewritten reply, and the app carries on as normal
```

A new `DemoClient` is made for every API call. Each one takes `DemoSanitizer.instance` and `DemoStreams.instance` when it's made. That's how the demo panel applies changes without a restart: saving replaces both instances, and the very next call uses the new ones.

### 11.2 The files

| File | What it holds |
| --- | --- |
| `lib/core/helpers/demo_data_helper.dart` | The `DEMO_DATA` flag (`demoDataEnabled`), plus `serverDisplayName`, `connectionDisplayAddress` and `secretDisplayValue`, which disguise values the app stores itself. Used by the server settings pages and anywhere a server name is shown. |
| `demo_client.dart` | `DemoClient`, the HTTP client wrapper that every API reply passes through. Decides what to sanitize, what to pass through, and when to add simulated streams. |
| `demo_sanitizer.dart` | `DemoSanitizer`, which rewrites replies: personas, hidden and archived rows, IP addresses, players, replaced words, and the leak check. Also `DemoPersona`. |
| `demo_streams.dart` | `DemoStreams`, which builds simulated sessions, keeps them, moves them forward in time, and handles terminating them. |
| `demo_scenario.dart` | The public, made-up data: the J names, avatar colors, made-up places, the nine stream setups, the default count, the rule for hiding photo and Other Videos libraries. Also the getters that turn each setting's text into something usable (`demoPrivateReplacements`, `demoStreamCounts`, ...). |
| `demo_settings.dart` | `DemoSettings`, which reads each setting from the panel's saved values or the build's values, and saves, resets and copies them. The list of settings the panel shows lives here. |
| `demo_panel_form.dart` | `DemoPanelForm`, the shared logic of both demo panel pages: the fields, Save, Reset and Copy. |
| `demo_avatar_server.dart` | `DemoAvatarServer`, a tiny web server on the device's loopback address that draws the persona pictures. |
| `lib/features/settings/presentation/pages/material/material_style_demo_panel_page.dart` | The demo panel in the Material style. |
| `lib/features/settings/presentation/pages/cupertino/cupertino_style_demo_panel_page.dart` | The demo panel in the Cupertino style. |
| `material_style_data_dump_page.dart`, `cupertino_style_data_dump_page.dart` | The Demo Panel row at the top of Data Dump. |
| `lib/dependency_injection.dart` | Loads the panel's saved values at startup, in demo builds only. |
| `test/core/demo/demo_sanitizer_test.dart` | Tests for all of the above. |

### 11.3 Commands that pass through untouched

These are listed in `DemoSanitizer.passthroughCommands`:

| Command | Why it passes through |
| --- | --- |
| `get_server_info`, `get_tautulli_info` | The app stores these. Stand-ins would be written to its database. |
| `get_date_formats` | Nothing to disguise. |
| `register_device` | Registration, stored by the app. |
| `terminate_session` | Real sessions must really be stopped. (Simulated ones are caught before this.) |
| `delete_image_cache`, `pms_image_proxy` | Not data; images and cache control. |

### 11.4 Commands that leave out archived data

Tautulli leaves archived users and libraries out of some replies unless asked for them with `include_archived=1`. Demo mode copies that for its own archived users and libraries, for the commands listed in `DemoSanitizer.archiveFilteredCommands`: `get_history`, `get_home_stats`, `get_libraries_table`, `get_library_media_info`, `get_library_names`, `get_library_user_stats`, `get_library_watch_time_stats`, `get_user`, `get_user_names`, `get_user_player_stats`, `get_user_watch_time_stats` and `get_users_table`. Rows from other replies are kept and only get the archived flag set.

### 11.5 Adding a setting

1. In `demo_settings.dart`, add the name to `DemoSettings.envFile` with its `String.fromEnvironment(...)`, and add an entry (name, panel label, example) to `sanitizing` or `streams`. The panel shows a field for it automatically, and Save, Reset and Copy include it.
2. In `demo_scenario.dart`, read it with `DemoSettings.instance['DEMO_YOUR_SETTING']` inside a getter, so it's read fresh each time (never in a `const` or a `final` that's computed once, or the panel can't change it).
3. Use it from `DemoSanitizer` or `DemoStreams`, taking it in the constructor the way the other settings are taken, so tests can pass their own value.
4. Add a test in `test/core/demo/demo_sanitizer_test.dart`.
5. Document it in this guide.

### 11.6 Adding a stream setup

Add a `DemoStream(...)` to `demoStreams` in `demo_scenario.dart`. The fields:

| Field | Meaning | Default |
| --- | --- | --- |
| `mediaType` | `movie`, `episode` or `track` | Required |
| `platform` | The platform name, as Plex reports it (`iOS`, `Roku`, `Tizen`) | Required |
| `platformName` | Picks the player's icon and color. Use a name the app knows; icons are in `lib/core/helpers/asset_helper.dart` and colors in `lib/core/helpers/color_palette_helper.dart` | Required |
| `product` | The Plex app's name (`Plex for Roku`, `Plexamp`) | Required |
| `state` | `playing`, `paused` or `buffering` | `playing` |
| `start` | How far in, from 0 to 1 | `0.3` |
| `decision` | `direct play`, `copy` (shown as Direct Stream) or `transcode` | `direct play` |
| `lan` | Local (`true`) or remote | `false` |
| `subtitles` | Shows subtitles (burned in when transcoding) | `false` |
| `hardware` | Hardware transcoding | `false` |
| `resolution` | The transcode's video resolution | `720p` |
| `bitrate` | The transcode's bitrate in kbps | `4000` |

### 11.7 Tests

```bash
flutter test test/core/demo/demo_sanitizer_test.dart
```

The tests use a fake server and cover personas, hiding, archiving, replacing, IP addresses, the leak check, simulated streams (counts, types, one of each type, chosen items, seeds, terminating), and the demo panel's saving, loading, copying and resetting.

---

## 12. Privacy rules

These keep real data out of the repository and out of screenshots:

1. **Real values only go in `demo.private.env`.** Real names, real library names, rating keys and anything else from your server never go in `demo_scenario.dart`, this guide, tests, commit messages or issues. Everything in the repository is public.
2. **Never commit `demo.private.env`.** It's git-ignored; keep it that way.
3. **Treat copied env text as private.** What Copy As Env File puts on the clipboard contains your private words.
4. **Check before you publish.** Look over every screenshot for names in titles, summaries, library names and artwork before it goes to a store. Run in debug mode and watch the `flutter run` output for `DEMO_DATA:` lines while you take them.
5. **Don't screenshot Data Dump or Logs.** Both show real values.
