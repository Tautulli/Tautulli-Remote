// Checks that every line in static/_redirects leads to a page and a heading that exist.
// npm runs this after every build. Released app versions open these links and cannot be corrected.
import {existsSync, readFileSync} from 'node:fs';

const at = (path) => new URL(path, import.meta.url);
const problems = [];
let checked = 0;

for (const line of readFileSync(at('static/_redirects'), 'utf8').split('\n')) {
  if (!line.trim() || line.startsWith('#')) continue;
  const [from, to] = line.trim().split(/\s+/);
  const [path, id] = to.split('#');
  const file = at(`build${path === '/' ? '/index' : path}.html`);
  checked++;
  if (!existsSync(file)) {
    problems.push(`${from} leads to ${path}, which is not a page.`);
  } else if (id && !id.startsWith(':') && !readFileSync(file, 'utf8').includes(` id="${id}"`)) {
    // generate-docs.mjs checks the headings behind a placeholder such as :code.
    problems.push(`${from} leads to ${to}, but that page has no heading with the ID "${id}".`);
  }
}

if (!checked) problems.push('Found no redirects.');
if (problems.length) {
  console.error(`static/_redirects has broken links:\n${problems.map((text) => `- ${text}`).join('\n')}`);
  process.exit(1);
}
console.log(`Checked ${checked} redirects.`);
