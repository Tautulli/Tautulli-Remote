---
title: Reverse Proxies and Authentication
sidebar_label: Reverse Proxies and Authentication
---

# Reverse Proxies and Authentication

If Tautulli is behind a reverse proxy such as NGINX, or a service such as Cloudflare, you may have to get past a login before the app can connect.

Tautulli's own username and password never go in the app. It signs in with its device token instead. This page is about logins that something else adds in front of Tautulli, except for [No password set](#no-password), which is for when Tautulli itself refuses the connection.

For help with the proxy itself, see [Why does Tautulli not work with my reverse proxy setup?](https://docs.tautulli.com/frequently-asked-questions#general-q10) in the Tautulli docs.

## What works

| In front of Tautulli | What to do |
| --- | --- |
| A username and password pop-up in the browser | [Basic authentication](#basic-authentication) |
| A proxy that accepts a secret in a header | [Custom headers](#custom-headers) |
| Cloudflare Access | [Service token](#cloudflare-access) |
| A login page, such as single sign-on | [Allow the API path](#login-pages) |
| Client certificates | Not supported. [Allow the API path](#login-pages) |

## Basic authentication {#basic-authentication}

1. While you're registering the server, tap **Add Custom HTTP Header**. If the server is already in the app, go to **Settings**, tap the server, then tap **Add Custom HTTP Header**.
2. Choose **Basic Authentication**.
3. Enter the **Username** and **Password** that the proxy asks for.
4. Tap **Save**.

The app stores this as a header named `Authorization`, and a server can only have one of those. To change the password, tap that header in the list.

When the proxy doesn't accept the login, the app says "Failed to connect to server".

## Custom headers {#custom-headers}

1. Open **Add Custom HTTP Header** as described above.
2. Choose **Custom**.
3. In **Header Key**, enter just the name, with no colon and no spaces.
4. In **Header Value**, enter the value.
5. Tap **Save**.

Repeat this for each header you need. The app sends them to both the primary and the secondary address.

## Cloudflare Access {#cloudflare-access}

The app can't show the Cloudflare login page. Give it a service token instead.

1. In the Cloudflare dashboard, [create a service token](https://developers.cloudflare.com/cloudflare-one/access-controls/service-credentials/service-tokens/). Copy the Client Secret right away, because Cloudflare only shows it once.
2. In the Access application that protects Tautulli, add a policy that includes this token. Set the policy's action to [Service Auth](https://developers.cloudflare.com/cloudflare-one/access-controls/policies/#service-auth). If you use **Allow**, Cloudflare still asks for a login.
3. In the app, add two [custom headers](#custom-headers):

| Header Key | Header Value |
| --- | --- |
| `CF-Access-Client-Id` | The Client ID |
| `CF-Access-Client-Secret` | The Client Secret |

Cloudflare shows each header as a name, a colon, and a value. Enter only the value in **Header Value**, without the name and the colon.

Service tokens can expire. If the app has worked for months and then stops connecting, check the token in Cloudflare first.

## Login pages {#login-pages}

An interactive login page, such as one from Authelia, Authentik, or Google, won't work in the app. When the app gets a login page where it expected an answer from Tautulli, it says "This address didn't lead to Tautulli". Up to v3.6.3, it's usually "Bad API Response".

First check whether your proxy can take [basic authentication](#basic-authentication) or a [header](#custom-headers) for this address. If it can't, let requests to the API skip the login. The app only uses the path `/api/v2`, or `/tautulli/api/v2` if Tautulli runs under a path such as `/tautulli`.

**Note:** This takes away a layer of protection. Anyone on the internet can then reach Tautulli's API, and only the API key and device tokens keep them out. Make the exception for that one path and nothing else, use `https`, and keep Tautulli up to date.

## No password set {#no-password}

If the app says "Tautulli refused the connection", your Tautulli has no password. Since version 2.19.0, a Tautulli without a password only accepts connections from your local network.

To fix it, set one:

1. On your home network, open Tautulli and go to **Settings > Web Interface**.
2. Enter an **Admin Username** and an **Admin Password**, then save.
3. Restart Tautulli when it asks.

You don't have to enter the password in the app or register again.

If you connect through a reverse proxy, you can get this error even at home. Setting a password fixes that too. If you'd rather not have one, both of these have to be true:

- The proxy sends the `X-Forwarded-For` header.
- **Enable HTTP Proxy** is on in Tautulli. It's under **Settings > Web Interface**, and you have to select **Show Advanced** to see it.

Even then, Tautulli refuses devices outside your network until you set a password. Tailscale addresses count as local.
