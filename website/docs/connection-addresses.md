---
title: Connection Addresses
sidebar_label: Connection Addresses
---

# Connection Addresses

The app connects to Tautulli at the address you give it, and you can add a second address for when the first one doesn't work.

To change an address later, go to **Settings** in the app, tap the server, then tap **Primary Connection** or **Secondary Connection**.

## Address format {#address-format}

An address is made up of:

- `http://` or `https://`, in lowercase.
- An IPv4 address, or a name with at least one dot.
- The port, if the address in your browser has one. Tautulli uses `8181` unless you changed it.
- The path, but only if Tautulli runs under one, such as `/tautulli`.

These all work:

- `http://192.168.1.10:8181`
- `http://nas.lan:8181`
- `https://tautulli.example.com`
- `https://example.com/tautulli`

The ones below don't. The app says "Enter a valid URL format", or "Leave blank or enter a valid URL format" if it's the secondary address.

| Address | Problem | Use instead |
| --- | --- | --- |
| `192.168.1.10:8181` | `http://` is missing | `http://192.168.1.10:8181` |
| `Http://192.168.1.10:8181` | Capital letter in `http` | `http://192.168.1.10:8181` |
| `http://tautulli:8181` | The name has no dot | The IP address, or a full name such as `http://tautulli.lan:8181` |
| `http://my_server.example.com` | Underscore in the name | A name without one, or the IP address |
| `http://nas.LAN:8181` | Capital letters after the last dot | `http://nas.lan:8181` |
| `http://tautulli.k8s` | Number after the last dot | The IP address, or a name that ends in letters |
| `http://[fd00::10]:8181` | IPv6 address | An IPv4 address or a name |

You'll get the same error if there's a space before or after the address. Keyboards often add one when they complete a word for you.

There are also a couple of addresses the app accepts but can't use:

- `http://localhost:8181` and `http://127.0.0.1:8181` point to the phone itself.
- `https://tautulli.example.com/home` is a page in Tautulli, so take off the `/home`.

## Secondary address {#secondary-address}

If you have one address that works both at home and away, use that one and leave the secondary address blank.

If no single address works everywhere, add a second one. The usual case is a public address that won't open while you're on your home Wi-Fi. Enter the public address as one and your home address, such as `http://192.168.1.10:8181`, as the other.

Both have to lead to the same Tautulli server, since they share one device token and the same custom headers. Registration only uses the primary address, so that's the one that has to work at the moment you register.

### How the app picks an address

The app starts with whichever address worked last. If that one fails for any reason, it tries the other, and if both fail you see an error. If Tautulli itself gave an error at one of them, such as **Invalid Device Token**, that's the one you see.

Once it has switched, it stays on that address, even after you restart the app. It won't go back to the primary address by itself while the secondary one still works. A dot in the server's settings marks the address in use.

To go back to the primary address right away, clear the secondary address and save, then enter it again.

You can't tie an address to a Wi-Fi network. If your public address also works at home but you'd rather use your home address there, block the public one on your home network, for example in your router's DNS settings. The app then switches when the public address fails. Your browser won't be able to open that address at home either.

## Slow to connect

By default, the app gives each address up to 15 seconds to answer. When you leave home, the first page can take that long to load before the app switches to the other address.

To make it switch sooner, lower **Settings > Server Timeout** in the app. If pages that used to load then say "Connection to server timed out.", raise it again.

## VPN and Tailscale

With a VPN to your home, connect it on your phone and use the same address you use at home.

With Tailscale, use the server's Tailscale IP address, such as `http://100.101.102.103:8181`, or its full name ending in `.ts.net`. The short machine name won't work because it has no dot.
