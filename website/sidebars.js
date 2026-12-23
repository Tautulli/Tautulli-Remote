// Every page is listed by id, so a missing page fails the build.

const category = (label, items) => ({type: 'category', label, collapsed: false, items});

/** @type {import('@docusaurus/plugin-content-docs').SidebarsConfig} */
export default {
  docs: [
    'index',
    category('Getting Started', [
      'requirements',
      'setup',
      'connection-addresses',
      'reverse-proxies',
      'certificates',
      'notifications',
    ]),
    category('Using Tautulli Remote', [
      'navigation',
      'activity',
      'history',
      'recently-added',
      'libraries',
      'media',
      'users',
      'statistics',
      'graphs',
      'settings',
    ]),
    category('Getting Help', ['troubleshooting', 'faq', 'support', 'privacy']),
    category('Project', ['changelog', 'contributing']),
  ],
};
