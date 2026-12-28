# Tautulli Remote docs

The source of https://docs.tautulliremote.com, built with Docusaurus. It needs Node 24 or newer.

## Run it

```
cd website
npm ci
npm start
```

The site opens at http://localhost:3000. Search works only in a production build: `npm run build`, then `npm run serve`. Stop the server before you build again, or its pages stop loading.

## Publish

`.github/workflows/docs.yml` builds and deploys every push.

| Branch | Site |
| --- | --- |
| `main` | https://docs.tautulliremote.com |
| `develop` | https://develop.docs.tautulliremote.com, with a notice bar and hidden from search engines |

The deploy uses the `docs` environment on GitHub, which holds `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID`. Limit the token to the Workers `tautulli-remote-docs` and `tautulli-remote-docs-develop`, so it can't change the push relay.

To fix the released docs between app releases, commit to `main`, then merge `main` into `develop`.

## What keeps the docs in step with the app

`generate-docs.mjs` runs before every start and build. Run it alone with `node website/generate-docs.mjs`. It needs no packages.

- It writes `docs/changelog.md` from the in-app changelog, and `docs/requirements.md` from `docs/_requirements.md` and the minimum versions in the app's source. Git ignores both.
- It fails if a setting in the app is missing from `docs/settings.md`, if a bold label on that page is no longer in the app, or an error message is missing from `docs/troubleshooting.md`.

`check-links.mjs` runs after every build. It fails if a line in `static/_redirects` leads nowhere, or if a link in the app's `docs_links_helper.dart` has no line there. The `/go/` links in that file are for the app, which opens the old wiki up to v3.6.2. A new one has to be live on `main` before the app release that uses it. Once a release uses them, never remove or rename one.

The checks only prove that something is mentioned. They do not notice a changed default or a step that no longer works.

## Writing

The reader uses the app and may not be technical. Write the way you'd explain it to them in person, close to how the [Tautulli docs](https://docs.tautulli.com) read.

- Plain Markdown in `docs/`. One `#` heading that repeats the title, a short intro, then `##` and `###`.
- Second person, present tense, American spelling. Use contractions: "don't", "you'll", "it's".
- Mix short and long sentences. Join a step and its reason in some sentences and not in others. "X, so do Y" gets tiring when every sentence does it.
- Start with something useful, not with what the page is about to cover.
- Use a list for steps and for things that are really a list. Explain everything else in a paragraph.
- Leave out em dashes, rhetorical questions, and filler such as "simply" or "it's important to note".
- Number the steps of a task. Use a table only to compare or look up values.
- **Bold** only for text that is on the screen, spelled as in the app: **Settings > Advanced > Show Archived Data**. Use `code` for addresses, header names, and anything typed.
- Write "in Tautulli" or "in the app" whenever both could be meant.
- The Material and Cupertino styles have nearly the same features. Describe a feature once and add a short sentence where a control is in a different place. Name the style, not the platform, because either style runs on both.
- Tag a feature that is new since the last release or two with "Since v3.6.2".
- Describe the app as it is released. If a bug gets in the reader's way, give the workaround, and take it out in the change that fixes the bug.
- Do not repeat minimum versions. Link to [Requirements](docs/_requirements.md).
- Link to https://docs.tautulli.com for anything done in Tautulli itself, and check that the page is on the released site.
- `**Note:**` starts a note. Use few of them.
- Keep heading IDs that are written out, such as `{#device-tokens}`. Links from the app and the old wiki depend on them.

## Screenshots

Every page under "Using Tautulli Remote" has at least one. On other pages, use a screenshot only where a control is hard to describe. No step may depend on the picture alone.

- Take them in demo mode (`lib/core/demo/README.md`), in both styles, on one phone. Switch the style under **Settings > Appearance**. Set `DEMO_STREAMS=replace` and `DEMO_STREAM_SEED`, so both show the same streams. Take a pair back to back, because the rest comes from a live server, and dismiss the phone's own notifications so no icons show by the clock.
- Demo mode does not cover registration, notifications, Data Dump, or Logs. Check those pictures for real names, addresses, and tokens.
- Save them in `docs/images/` as `<screen>_material.webp` and `<screen>_cupertino.webp`, 600 pixels wide: `cwebp -q 80 -resize 600 0 in.png -o out.webp`.
- Put the Material picture first and the Cupertino one on the next line, under the line "Material (left) and Cupertino (right):". They then appear side by side.
- For Media Details, use an episode, so the bent arrow shows. Pick a different show from the one in the history details pictures.
- Library names are real in demo mode. Hide any that are private with `DEMO_HIDE` before you take a picture, and check the Libraries list and **Most Active Libraries** for others.
- Write alt text that says what the picture shows.
- For one of the app's icons in a table, use a Font Awesome SVG in `#808080`, which shows up in light and dark mode. Keep the license comment in the file.
