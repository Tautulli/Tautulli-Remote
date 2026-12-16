/// Stand-ins for demo builds. Values from the real server never belong here: this file is public.
/// Private words go in a git-ignored env file passed with `--dart-define-from-file=demo.private.env`:
///
/// ```
/// DEMO_REPLACE=Real words:Stand-in,Other:Another
/// DEMO_HIDE=Word or phrase,Another
/// DEMO_ARCHIVE=User or library name,Another
/// DEMO_STREAM_ITEMS=Server One:12345,,67890;Server Two:555
/// ```
///
/// The stream settings can go there too, or on the command line:
///
/// ```
/// DEMO_STREAMS=replace
/// DEMO_STREAM_COUNT=Server One:3;Server Two:2
/// DEMO_STREAM_TYPES=movie,episode
/// DEMO_STREAM_SEED=7
/// ```
///
/// `DEMO_REPLACE` changes text anywhere in a reply, library names included. `DEMO_HIDE` drops every
/// row that contains one of its phrases; a library whose name matches takes its items with it.
/// `DEMO_ARCHIVE` shows the users and libraries whose real names contain one of its phrases as
/// archived, so they appear only with Show Archived Data on. `DEMO_STREAM_ITEMS` picks the items of
/// a server's scripted streams in order, by rating key; a blank place keeps the pick from history.
///
/// The demo panel, at the top of Data Dump, changes any of these on the device until reset.
library;

import 'demo_settings.dart';

/// Every persona is a J name with the last name Doe.
const demoFirstNames = [
  'John',
  'Jane',
  'Jack',
  'Julia',
  'James',
  'Jessica',
  'Jacob',
  'Jasmine',
  'Jason',
  'Jenna',
  'Jordan',
  'Josephine',
  'Joel',
  'Joanna',
  'Jonah',
  'Juliet',
  'Jared',
  'Jade',
  'Julian',
  'Jenny',
  'Jeremy',
  'Joy',
  'Jesse',
  'June',
  'Joseph',
  'Janet',
  'Justin',
  'Jillian',
  'Jake',
  'Joan',
  'Jasper',
  'Jocelyn',
  'Jeff',
  'Judy',
  'Joshua',
  'Jamie',
  'Jerome',
  'Josie',
  'Jay',
  'Jolene',
  'Javier',
  'Jada',
  'Jonas',
  'Jemma',
  'Jude',
  'Juniper',
  'Jett',
  'Jacqueline',
  'Jaxon',
  'Janelle',
  'Jimmy',
  'Joyce',
  'Jensen',
  'Joelle',
  'Johnny',
  'Jana',
  'Jayden',
  'Jeanette',
  'Jill',
  'Jeanne',
  'Jeffrey',
  'Joanne',
  'Jalen',
  'Janice',
  'Jaime',
  'Joey',
  'Juanita',
  'Jules',
  'Jethro',
  'Jean',
  'Jonathan',
  'Jodie',
];
const demoLastName = 'Doe';

/// Backgrounds for Plex-style avatars, a white letter on a colored circle.
const demoAvatarColors = [
  0xFFE53935,
  0xFFD81B60,
  0xFF8E24AA,
  0xFF5E35B1,
  0xFF3949AB,
  0xFF1E88E5,
  0xFF00ACC1,
  0xFF00897B,
  0xFF43A047,
  0xFFFB8C00,
  0xFFF4511E,
  0xFF6D4C41,
  0xFF546E7A,
];

/// Personal photos and home videos rarely belong in a screenshot. Plex makes an Other Videos library a
/// movie library with no agent.
bool demoHidesLibraryType(Map<String, dynamic> row) =>
    row['section_type'] == 'photo' || (row['section_type'] == 'movie' && '${row['agent']}'.endsWith('.agents.none'));

const demoLocations = [
  {'city': 'Portland', 'region': 'Oregon', 'code': 'US', 'country': 'United States', 'timezone': 'America/Los_Angeles'},
  {'city': 'Austin', 'region': 'Texas', 'code': 'US', 'country': 'United States', 'timezone': 'America/Chicago'},
  {'city': 'Toronto', 'region': 'Ontario', 'code': 'CA', 'country': 'Canada', 'timezone': 'America/Toronto'},
];

/// A way a scripted stream on the Activity page plays. Its item is a random recent play of
/// [mediaType] (`movie`, `episode` or `track`) from the server's history.
class DemoStream {
  final String mediaType;
  final String state;

  /// How far into the item playback is when the app starts, from 0 to 1.
  final double start;

  /// `direct play`, `copy` or `transcode`.
  final String decision;
  final String platform;
  final String platformName;
  final String product;
  final bool lan;
  final bool subtitles;
  final bool hardware;

  /// The transcode's video resolution and bitrate in kbps.
  final String resolution;
  final int bitrate;

  const DemoStream({
    required this.mediaType,
    required this.platform,
    required this.platformName,
    required this.product,
    this.state = 'playing',
    this.start = 0.3,
    this.decision = 'direct play',
    this.lan = false,
    this.subtitles = false,
    this.hardware = false,
    this.resolution = '720p',
    this.bitrate = 4000,
  });
}

/// `overlay` adds the scripted streams to the real streams; `replace` shows them instead.
String get demoStreamMode => DemoSettings.instance[DemoSettings.streamMode];

/// How many scripted streams a server gets when `DEMO_STREAM_COUNT` doesn't say.
const demoDefaultStreamCount = 3;

/// The ways a scripted stream can play. Each server takes its streams from here at random, among
/// those whose media type `DEMO_STREAM_TYPES` allows, one of each type first.
const demoStreams = [
  DemoStream(mediaType: 'movie', platform: 'tvOS', platformName: 'atv', product: 'Plex for Apple TV', lan: true),
  DemoStream(
    mediaType: 'movie',
    platform: 'Roku',
    platformName: 'roku',
    product: 'Plex for Roku',
    state: 'buffering',
    start: 0.05,
    decision: 'transcode',
    resolution: '1080p',
    bitrate: 8000,
  ),
  DemoStream(
    mediaType: 'movie',
    platform: 'Tizen',
    platformName: 'samsung',
    product: 'Plex for Samsung',
    start: 0.64,
    lan: true,
  ),
  DemoStream(
    mediaType: 'movie',
    platform: 'Xbox',
    platformName: 'xbox',
    product: 'Plex for Xbox',
    state: 'paused',
    start: 0.27,
    decision: 'copy',
  ),
  DemoStream(
    mediaType: 'episode',
    platform: 'Android',
    platformName: 'android',
    product: 'Plex for Android (Mobile)',
    start: 0.18,
    decision: 'transcode',
    hardware: true,
    subtitles: true,
  ),
  DemoStream(
    mediaType: 'episode',
    platform: 'Chrome',
    platformName: 'chrome',
    product: 'Plex Web',
    state: 'paused',
    start: 0.71,
    decision: 'copy',
  ),
  DemoStream(mediaType: 'episode', platform: 'iOS', platformName: 'ios', product: 'Plex for iOS', start: 0.52),
  DemoStream(
    mediaType: 'track',
    platform: 'iOS',
    platformName: 'plexamp',
    product: 'Plexamp',
    lan: true,
  ),
  DemoStream(
    mediaType: 'track',
    platform: 'Android',
    platformName: 'plexamp',
    product: 'Plexamp',
    start: 0.6,
    decision: 'transcode',
    bitrate: 320,
  ),
];

const demoChannelCallSign = 'KTRM';
const demoOptimizedVersionTitle = 'Optimized for Mobile';

String get _replace => DemoSettings.instance['DEMO_REPLACE'];
String get _hide => DemoSettings.instance['DEMO_HIDE'];
String get _archive => DemoSettings.instance['DEMO_ARCHIVE'];
String get _streamItems => DemoSettings.instance['DEMO_STREAM_ITEMS'];
String get _streamCounts => DemoSettings.instance['DEMO_STREAM_COUNT'];
String get _streamTypes => DemoSettings.instance['DEMO_STREAM_TYPES'];

/// Words replaced wherever they appear, from `DEMO_REPLACE`.
Map<String, String> get demoPrivateReplacements => {
  for (final pair in _replace.split(','))
    if (pair.contains(':')) pair.substring(0, pair.indexOf(':')).trim(): pair.substring(pair.indexOf(':') + 1).trim(),
}..remove('');

/// Phrases whose rows are left out of every reply, from `DEMO_HIDE`.
Set<String> get demoPrivateHidden => _phrases(_hide);

/// Phrases whose users and libraries are shown as archived, from `DEMO_ARCHIVE`.
Set<String> get demoPrivateArchived => _phrases(_archive);

/// Rating keys for the scripted streams of each server stand-in, from `DEMO_STREAM_ITEMS`.
Map<String, List<String>> get demoPrivateStreamItems => {
  for (final MapEntry(:key, :value) in _perServer(_streamItems).entries)
    key: [for (final ratingKey in value.split(',')) ratingKey.trim()],
};

/// Scripted streams per server stand-in, from `DEMO_STREAM_COUNT`.
Map<String, int> get demoStreamCounts => {
  for (final MapEntry(:key, :value) in _perServer(_streamCounts).entries) key: ?int.tryParse(value.trim()),
};

/// The media types scripted streams play, from `DEMO_STREAM_TYPES`.
Set<String> get demoStreamTypes => _streamTypes.isEmpty ? const {'movie', 'episode', 'track'} : _phrases(_streamTypes);

/// Makes the random picks of scripted streams repeat, from `DEMO_STREAM_SEED`; 0 picks anew each launch.
int get demoStreamSeed => int.tryParse(DemoSettings.instance['DEMO_STREAM_SEED']) ?? 0;

/// `Server One:a;Server Two:b` as `{'Server One': 'a', 'Server Two': 'b'}`.
Map<String, String> _perServer(String list) => {
  for (final server in list.split(';'))
    if (server.contains(':'))
      server.substring(0, server.indexOf(':')).trim(): server.substring(server.indexOf(':') + 1),
};

Set<String> _phrases(String list) => {
  for (final phrase in list.split(','))
    if (phrase.trim().isNotEmpty) phrase.trim().toLowerCase(),
};
