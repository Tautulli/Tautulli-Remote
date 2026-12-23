// @ts-check
import {readFileSync} from 'node:fs';

const repo = 'https://github.com/Tautulli/Tautulli-Remote';
const url = 'https://docs.tautulliremote.com';
const prerelease = process.env.DOCS_BRANCH === 'develop';

// The newest version in the in-app changelog.
const [, appVersion] = readFileSync(
  new URL('../lib/features/changelog/data/datasources/changelog_data_source.dart', import.meta.url),
  'utf8',
).match(/"version": "(v[^"]+)"/);

// These pages are written by generate-docs.mjs, so their edit links open the source.
const editSources = {
  'changelog.md': 'lib/features/changelog/data/datasources/changelog_data_source.dart',
  'requirements.md': 'website/docs/_requirements.md',
};

/** @type {import('@docusaurus/types').Config} */
export default {
  title: 'Tautulli Remote',
  tagline: 'The companion app for Tautulli',
  favicon: 'img/logo.png',
  url,
  baseUrl: '/',
  trailingSlash: false,

  onBrokenLinks: 'throw',
  onBrokenAnchors: 'throw',
  markdown: {
    // .md files are CommonMark. Only .mdx files get MDX parsing.
    format: 'detect',
    hooks: {onBrokenMarkdownLinks: 'throw', onBrokenMarkdownImages: 'throw'},
  },

  presets: [
    [
      'classic',
      /** @type {import('@docusaurus/preset-classic').Options} */
      ({
        docs: {
          routeBasePath: '/',
          sidebarPath: './sidebars.js',
          editUrl: ({docPath}) => `${repo}/edit/develop/${editSources[docPath] ?? `website/docs/${docPath}`}`,
        },
        blog: false,
        pages: false,
        theme: {customCss: './src/css/custom.css'},
      }),
    ],
  ],

  themes: [
    [
      '@easyops-cn/docusaurus-search-local',
      {hashed: 'filename', docsRouteBasePath: '/', indexBlog: false, indexPages: false},
    ],
  ],

  themeConfig: {
    colorMode: {defaultMode: 'dark'},
    ...(prerelease && {
      announcementBar: {
        content: `These docs may describe changes that are not in the app stores yet. <a href="${url}">Read the released docs</a>.`,
        backgroundColor: 'var(--ifm-color-emphasis-100)',
        textColor: 'var(--ifm-font-color-base)',
        isCloseable: false,
      },
    }),
    navbar: {
      title: 'Tautulli Remote',
      logo: {alt: '', src: 'img/logo.png'},
      items: [
        {href: 'https://docs.tautulli.com', label: 'Tautulli docs', position: 'right'},
        {href: 'https://tautulli.com/discord', label: 'Discord', position: 'right'},
        {href: repo, label: 'GitHub', position: 'right'},
      ],
    },
    footer: {
      copyright:
        `These docs cover Tautulli Remote ${appVersion}.<br>` +
        'Tautulli Remote is not affiliated with, sponsored, or endorsed by Plex, Inc. Plex is a trademark of Plex, Inc.',
    },
  },
};
