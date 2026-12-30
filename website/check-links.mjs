// Checks that every line in static/_redirects leads to a page and a heading that exist, and that every link in the
// app's docs_links_helper.dart opens this site and has a line there.
// npm runs this after every build. Released app versions open these links and cannot be corrected.
import {existsSync, readFileSync} from 'node:fs';

const at = (path) => new URL(path, import.meta.url);
const problems = [];
const links = new Set();

for (const line of readFileSync(at('static/_redirects'), 'utf8').split('\n')) {
  if (!line.trim() || line.startsWith('#')) continue;
  const [from, to] = line.trim().split(/\s+/);
  const [path, id] = to.split('#');
  const file = at(`build${path === '/' ? '/index' : path}.html`);
  links.add(from);
  if (!existsSync(file)) {
    problems.push(`${from} leads to ${path}, which is not a page.`);
  } else if (id && !id.startsWith(':') && !readFileSync(file, 'utf8').includes(` id="${id}"`)) {
    // generate-docs.mjs checks the headings behind a placeholder such as :code.
    problems.push(`${from} leads to ${to}, but that page has no heading with the ID "${id}".`);
  }
}

const APP_LINKS = 'lib/core/helpers/docs_links_helper.dart';
const helper = readFileSync(at(`../${APP_LINKS}`), 'utf8');
const inApp = [...helper.matchAll(/'\$docsUrl(\/[^']*)'/g)].map(([, path]) => path.replace('$', ':'));
const [, site] = readFileSync(at('docusaurus.config.js'), 'utf8').match(/^const url = '(.+)';$/m) ?? [];
if (!site || !helper.includes(`docsUrl = '${site}';`)) problems.push(`docsUrl in ${APP_LINKS} is not the site's address, ${site}.`);
if (!inApp.length) problems.push(`Found no short links in ${APP_LINKS}.`);
for (const link of inApp) {
  if (!links.has(link)) problems.push(`${APP_LINKS} uses ${link}, which has no line in static/_redirects.`);
}

if (problems.length) {
  console.error(`The app's links to the docs are broken:\n${problems.map((text) => `- ${text}`).join('\n')}`);
  process.exit(1);
}
console.log(`Checked ${links.size} redirects and ${inApp.length} links in the app.`);
