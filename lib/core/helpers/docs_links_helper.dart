const String docsUrl = 'https://docs.tautulliremote.com';

// Released versions keep using these short links. Each needs a line in website/static/_redirects.
const String docsDeviceTokensUrl = '$docsUrl/go/device-tokens';

const String docsLibraryRefreshUrl = '$docsUrl/go/library-refresh';

const String docsNotificationsUrl = '$docsUrl/go/notifications';

const String docsServerVersionUrl = '$docsUrl/go/server-version';

const String docsSupportUrl = '$docsUrl/go/support';

const String docsTerminationUrl = '$docsUrl/go/termination';

/// The troubleshooting section for an error, by the key of its message.
String docsErrorUrl(String code) => '$docsUrl/go/error/$code';
