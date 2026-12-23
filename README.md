# Tautulli Remote
A mobile companion app for [Tautulli](https://tautulli.com/) written with Dart and Flutter.

Tautulli Remote is available for Android and iOS and can be downloaded from the Google Play Store and Apple App Store respectively.

<a href='https://play.google.com/store/apps/details?id=com.tautulli.tautulli_remote&pcampaignid=pcampaignidMKT-Other-global-all-co-prtnr-py-PartBadge-Mar2515-1'><img alt='Get it on Google Play' src='https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png' width="150"/></a>
<a href="https://apps.apple.com/us/app/tautulli-remote/id1570909086?platform=iphone"><img src="https://tools.applemediaservices.com/api/badges/download-on-the-app-store/black/en-us?size=250x83&amp;" alt="Download on the App Store" style="border-radius: 13px; width: 125px; height: 58px;"></a>

## AI Disclosure (December 23, 2026)
As AI tools become more useful, I believe it is important to provide a space to transparently disclose how I am using these tools. 

I took over development of Tautulli Remote back in 2020 by starting to learn Dart and Flutter. Before v3.5.0 I used an AI tool to solve a single Gradle migration issue for the Android version. With the release of v3.5.0 I have slowly be leveraging these tools more. With Tautulli Remote I will always manually review the changes before accepting anything. I intend to keep the below sections updated as any use of these tools changes. If you have any questions that are not answered below, please open an issue and I will make sure they get included.

### How I Have Used (and Plan to Use) AI Tools
- Provide some context alongside an error message to better understand the source of the issue.
- Create a plan for implementing new features.
- Execute initial implementation/changes for features.
- Ask for recommendations on Cupertino theme icons, widgets, etc. that accomplish what I have in the Material theme (and vice versa).
- Ask to review code to look for issues or inefficiencies and provide recommendations.
- Draft the [user documentation](https://docs.tautulliremote.com), which I review before publishing.

### How I Have Not Used AI Tools
- No AI code has been used without thorough review.
- No AI media generation of any kind.

## Features
- Multiple Tautulli server support.
- View the activity for all your servers from a single page.
- Terminate streams (requires Plex Pass).
- View history and filter by user, media type, and stream type.
- Receive [encrypted notifications](https://docs.tautulli.com/frequently-asked-questions#notifications-cryptography) from Tautulli.
- Navigate through your libraries without going to Plex.
- Open an item in the Plex app right from Tautulli Remote.
- Supports basic authentication.
- Multiple connection addresses with automatic failover.
- And more!

## Support
[![Docs](https://img.shields.io/badge/docs-website-lightgrey?style=flat-square)](https://docs.tautulliremote.com)
[![Discord](https://img.shields.io/discord/183396325142822912?label=discord&style=flat-square&color=7289DA)](https://tautulli.com/discord)
[![Reddit](https://img.shields.io/reddit/subreddit-subscribers/tautulli?label=reddit&style=flat-square&color=FF5700)](https://reddit.com/r/Tautulli)
[![GitHub](https://img.shields.io/badge/github-issues-lightgrey?style=flat-square)](https://github.com/Tautulli/Tautulli-Remote/issues)

If you think you've found a bug in Tautulli Remote make sure you:
- Update to the latest version of Tautulli Remote and Tautulli
- Check the Tautulli Remote in-app changelog & announcements.
- Check the Tautulli and Tautulli Remote logs, you just might find the solution yourself!
- Check [Troubleshooting](https://docs.tautulliremote.com/troubleshooting) and the [FAQ](https://docs.tautulliremote.com/faq) to see if your issue is mentioned.
- For basic questions try asking on [Discord](https://tautulli.com/discord), or [Reddit](https://reddit.com/r/Tautulli) first before opening an issue.

##### If nothing has worked:
1. Please check the [issues tracker](https://github.com/Tautulli/Tautulli-Remote/issues) to see if someone else has already reported the bug.
If this is a new bug, open a [bug report](https://github.com/Tautulli/Tautulli-Remote/issues/new/choose) on the issues tracker.
3. Provide a clear title to easily help identify your problem.
4. Use proper [Markdown syntax](https://help.github.com/articles/github-flavored-markdown) to structure your post.
5. Make sure to fill out the required information on the issue template.
6. Close your issue when it's solved! If you found the solution yourself please comment so that others benefit from it.

## Feature Requests
1. Pleases check the [issues tracker](https://github.com/Tautulli/Tautulli-Remote/issues) to see if someone else has already requested the feature. If a similar idea has already been requested, _give it a thumbs up_. **Do not comment with `+1` or something similar as it creates unnecessary spam**.

2. If this is a new feature request, open a [feature request](https://github.com/Tautulli/Tautulli-Remote/issues/new/choose) on the issues tracker.

## Translations
[Weblate](https://hosted.weblate.org/engage/tautulli-remote/) is used for translations and your help with localizing Tautulli Remote would be greatly appreciated! If your language is not listed below please open a [new language request](https://github.com/Tautulli/Tautulli-Remote/issues/new/choose) on the issues tracker.

<a href="https://hosted.weblate.org/engage/tautulli-remote/">
<img src="https://hosted.weblate.org/widgets/tautulli-remote/-/multi-auto.svg" alt="Translation status" />
</a>

## Contributing
You can help improve Tautulli Remote! Check out the [Contribution Guide](CONTRIBUTING.md) to get started.

## License
[![GPLv3](https://img.shields.io/badge/License-GPLv3%20License-orange?style=flat-square)](https://github.com/Tautulli/Tautulli-Remote/blob/main/LICENSE)

This is free software under the GPL v3 open source license. Feel free to do with it what you wish,
but any modification must be open sourced. A copy of the license is included.
