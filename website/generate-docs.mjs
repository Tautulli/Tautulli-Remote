// Writes the pages that come from the app's source, then checks that the docs cover the app.
// npm runs this before every start and build. It needs no packages: node website/generate-docs.mjs
//
// docs/changelog.md is the in-app changelog.
// docs/requirements.md is docs/_requirements.md with the minimum versions filled in.
//
// Checks:
// - Every label on the app's settings pages is a heading or a bold label in docs/settings.md.
// - Every bold label in docs/settings.md is still in the app.
// - Every error message in the app is a heading in docs/troubleshooting.md, with its key as the heading ID.
import {globSync, readFileSync, writeFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {runInNewContext} from 'node:vm';

const ROOT = fileURLToPath(new URL('../', import.meta.url));
const read = (path) => readFileSync(ROOT + path, 'utf8');

const problems = [];
const problem = (message) => problems.push(message);

/** The first match of `pattern` in a file, or a problem that names what is missing. */
function find(path, pattern, what) {
  const match = read(path).match(pattern);
  if (!match) problem(`${path}: could not find ${what}. Update generate-docs.mjs if it moved.`);
  return match?.slice(1) ?? [];
}

// --- Changelog ---

const CHANGELOG = 'lib/features/changelog/data/datasources/changelog_data_source.dart';
const TYPES = {important: 'Notes', new: 'New', improvement: 'Improvements', fix: 'Fixes', '': ''};
// There were 60 versions in December 2026. Fewer means the file was not read correctly.
const MIN_VERSIONS = 60;

/** The versions in the in-app changelog, newest first. */
function changelogVersions() {
  const source = read(CHANGELOG);
  // The Dart map is also a valid JavaScript object.
  return runInNewContext(`(${source.slice(source.indexOf('{'), source.lastIndexOf('}') + 1)})`).data;
}

/** The app shows the text as it is, so Markdown must not treat any of it as formatting. */
const escapeMarkdown = (text) => text.replace(/[\\`*_~[\]<&]/g, '\\$&');

function changelog(versions) {
  if (versions.length < MIN_VERSIONS) {
    problem(`${CHANGELOG}: read ${versions.length} versions, expected at least ${MIN_VERSIONS}.`);
  }

  const lines = ['---', 'title: Changelog', 'sidebar_label: Changelog', 'toc_max_heading_level: 2', '---', '', '# Changelog', ''];
  lines.push('What changed in each version. The app shows the same list under **Settings > Changelog**.', '');

  for (const {version, date, intro, changes, ...others} of versions) {
    lines.push(`## ${version} {#${version}}`, '', `*${date}*`, '');
    if (intro) lines.push(...escapeMarkdown(intro).split('\n').flatMap((line) => [line, '']));
    if (intro?.includes('$')) problem(`${CHANGELOG}: ${version} has a "$" in its intro.`);
    const unknown = [others, ...changes.map(({type, detail, additional, ...rest}) => rest)].flatMap(Object.keys);
    if (unknown.length) problem(`${CHANGELOG}: ${version} has fields that changelog() does not write: ${unknown.join(', ')}.`);
    for (const {type} of changes) {
      if (!(type in TYPES)) problem(`${CHANGELOG}: ${version} has the unknown change type "${type}".`);
    }
    for (const [type, label] of Object.entries(TYPES)) {
      const entries = changes.filter((change) => change.type === type);
      if (!entries.length) continue;
      if (label) lines.push(`**${label}**`, '');
      for (const {detail, additional} of entries) {
        // Dart would replace $name with a value, but here it stays as text.
        if (`${detail}${additional}`.includes('$')) problem(`${CHANGELOG}: ${version} has a "$" in an entry: ${detail}`);
        lines.push(`- ${escapeMarkdown(detail)}${additional ? ` *${escapeMarkdown(additional)}*` : ''}`);
      }
      lines.push('');
    }
  }
  return lines.join('\n');
}

// --- Requirements ---

// API levels have no version name in the source.
const ANDROID_VERSIONS = {24: '7.0', 25: '7.1', 26: '8.0', 27: '8.1', 28: '9', 29: '10', 30: '11', 31: '12', 33: '13'};

function requirements(appVersion) {
  const versions = 'lib/core/requirements/tautulli_version.dart';
  const [api] = find('android/app/build.gradle', /minSdk(?:Version)?\s*=?\s*(\d+)/, 'the minimum Android API level');
  if (api && !ANDROID_VERSIONS[api]) problem(`generate-docs.mjs: add the Android version name for API level ${api}.`);

  const values = {
    app: appVersion.slice(1),
    tautulli: find(versions, /tautulliServer = Version\((\d+, \d+, \d+)\)/, 'the minimum Tautulli version')[0],
    tautulliPush: find(versions, /tautulliServerPush = Version\((\d+, \d+, \d+)\)/, 'the Tautulli version for notifications')[0],
    android: ANDROID_VERSIONS[api],
    // The app's own value, because the project and the extensions have theirs in the same file.
    ios: find(
      'ios/Runner.xcodeproj/project.pbxproj',
      /IPHONEOS_DEPLOYMENT_TARGET = ([\d.]+);(?:(?!isa = )[\s\S])*?PRODUCT_BUNDLE_IDENTIFIER = com\.tautulli\.tautulliRemote;/,
      'the minimum iOS version',
    )[0],
  };

  return read('website/docs/_requirements.md').replace(/\{\{(\w+)\}\}/g, (placeholder, name) => {
    if (!(name in values)) problem(`docs/_requirements.md: unknown placeholder ${placeholder}.`);
    return String(values[name]).replaceAll(', ', '.');
  });
}

// --- Checks ---

const en = JSON.parse(read('assets/translations/en.json'));

/** Every heading in a page, as {text, id}. */
const headings = (page) =>
  [...page.matchAll(/^#{1,6} (.+?)(?: \{#([^}]+)\})?$/gm)].map(([, text, id]) => ({text, id}));

// Choices, buttons, and group headings that docs/settings.md does not need to name.
const NOT_SETTINGS = new Set(
  ['faster', 'fast', 'normal', 'default', 'slow', 'slower', 'select', 'close', 'learn_more', 'font', 'theme', 'visuals', 'operations']
    .map((name) => `${name}_title`),
);
// Bold in docs/settings.md, but not text in the app.
const NOT_IN_APP = new Set(['Note:', 'Tautulli Remote App']);
// There were 57 labels in December 2026. Fewer means a setting was removed or this no longer finds its widget.
const MIN_SETTINGS = 57;

function checkSettings() {
  const files = [
    ...globSync('lib/features/settings/presentation/widgets/*/{groups,list_tiles,buttons}/*.dart', {cwd: ROOT}),
    ...globSync('lib/features/settings/presentation/pages/*/*_{settings,advanced,appearance,accessibility}_page.dart', {cwd: ROOT}),
  ];
  const settings = new Map();
  for (const file of files) {
    const source = read(file);
    for (const [, key] of source.matchAll(/LocaleKeys\.(\w+_title)\b/g)) {
      if (!key.endsWith('_dialog_title') && !NOT_SETTINGS.has(key)) settings.set(en[key], key);
    }
    // Names that are the same in every language are not in en.json.
    for (const [, text] of source.matchAll(/\btitle(?:Text)?:\s*(?:const\s+)?(?:Text\(\s*)?'([^'$]+)'/g)) {
      settings.set(text, file.split('/').pop());
    }
  }
  if (settings.size < MIN_SETTINGS) {
    problem(`Found ${settings.size} setting labels in the app, expected at least ${MIN_SETTINGS}. If a setting was removed, remove it from docs/settings.md and lower MIN_SETTINGS. If a file moved, update checkSettings().`);
  }

  const page = read('website/docs/settings.md');
  const bold = [...page.matchAll(/\*\*(.+?)\*\*/g)].flatMap(([, text]) => text.split(' > '));
  const labels = [...headings(page).map(({text}) => text), ...bold];
  // {} stands for a value, such as the server name.
  const matches = (label, text) => new RegExp(`^${label.split('{}').map(RegExp.escape).join('.+')}$`).test(text);
  for (const [label, source] of settings) {
    // "Clear App Image Cache" is a setting of its own, so it does not count for "Clear {} Image Cache".
    if (!labels.some((text) => (settings.has(text) ? text === label : matches(label, text)))) {
      problem(`docs/settings.md: "${label}" (${source}) is not a heading or a bold label. If the app renamed it, search the other pages too. If it is not a setting, add it to NOT_SETTINGS in generate-docs.mjs.`);
    }
  }
  const inApp = [...Object.values(en), ...settings.keys()];
  for (const text of new Set(bold)) {
    if (!NOT_IN_APP.has(text) && !inApp.some((label) => matches(label, text))) {
      problem(`docs/settings.md: "${text}" is bold but not in the app. If the app renamed it, search the other pages too. If it is not text in the app, add it to NOT_IN_APP in generate-docs.mjs.`);
    }
  }
  return settings.size;
}

// There were 16 messages in en.json in December 2026, plus the timeout message.
const MIN_ERRORS = 15;

function checkErrors() {
  const errors = Object.entries(en).filter(([key]) => key.startsWith('error_message_'));
  // Until this message moves to en.json, it is a constant in the app.
  if (!en.error_message_timeout) {
    const [timeout] = find('lib/core/helpers/failure_helper.dart', /timeoutMessage = '(.+)';/, 'the timeout message');
    errors.push(['error_message_timeout', timeout]);
  }
  if (errors.length < MIN_ERRORS) {
    problem(`Found ${errors.length} error messages in the app, expected at least ${MIN_ERRORS}. Update checkErrors().`);
  }

  const found = headings(read('website/docs/troubleshooting.md'));
  for (const [key, text] of errors) {
    if (!found.some((heading) => heading.id === key && heading.text === text)) {
      problem(`docs/troubleshooting.md: add this heading for an error in the app: ## ${text} {#${key}}`);
    }
  }
  return errors.length;
}

const versions = changelogVersions();
const pages = {'changelog.md': changelog(versions), 'requirements.md': requirements(versions[0].version)};
const settings = checkSettings();
const errors = checkErrors();

if (problems.length) {
  console.error(`The docs do not match the app:\n${problems.map((text) => `- ${text}`).join('\n')}`);
  process.exit(1);
}
for (const [name, text] of Object.entries(pages)) writeFileSync(`${ROOT}website/docs/${name}`, text);
console.log(`Wrote ${Object.keys(pages).join(' and ')}. Checked ${settings} settings and ${errors} errors.`);
