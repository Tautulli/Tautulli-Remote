/// Stand-ins for demo builds. Values from the real server never belong here: this file is public.
/// Private words go in a git-ignored env file passed with `--dart-define-from-file=demo.private.env`:
///
/// ```
/// DEMO_REPLACE=Real words:Stand-in,Other:Another
/// DEMO_HIDE=Word or phrase,Another
/// DEMO_ARCHIVE=User or library name,Another
/// ```
///
/// `DEMO_REPLACE` changes text anywhere in a reply, library names included. `DEMO_HIDE` drops every
/// row that contains one of its phrases; a library whose name matches takes its items with it.
/// `DEMO_ARCHIVE` shows the users and libraries whose real names contain one of its phrases as
/// archived, so they appear only with Show Archived Data on.
library;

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

const demoChannelCallSign = 'KTRM';
const demoOptimizedVersionTitle = 'Optimized for Mobile';

const _replace = String.fromEnvironment('DEMO_REPLACE');
const _hide = String.fromEnvironment('DEMO_HIDE');
const _archive = String.fromEnvironment('DEMO_ARCHIVE');

/// Words replaced wherever they appear, from `DEMO_REPLACE`.
Map<String, String> get demoPrivateReplacements => {
  for (final pair in _replace.split(','))
    if (pair.contains(':')) pair.substring(0, pair.indexOf(':')).trim(): pair.substring(pair.indexOf(':') + 1).trim(),
}..remove('');

/// Phrases whose rows are left out of every reply, from `DEMO_HIDE`.
Set<String> get demoPrivateHidden => _phrases(_hide);

/// Phrases whose users and libraries are shown as archived, from `DEMO_ARCHIVE`.
Set<String> get demoPrivateArchived => _phrases(_archive);

Set<String> _phrases(String list) => {
  for (final phrase in list.split(','))
    if (phrase.trim().isNotEmpty) phrase.trim().toLowerCase(),
};
