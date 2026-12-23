---
title: Certificates
sidebar_label: Certificates
---

# Certificates

If your server uses `https`, the app checks its certificate before it connects. When something is wrong with the certificate, the app either asks you about it or refuses to connect.

## The app asks whether to trust a certificate {#self-signed}

You may see **Certificate Verification Failed** when you register a server, which is the only time the app asks. It means the app can't confirm that the certificate is genuine, usually for one of these reasons:

- The certificate is self-signed, such as one made by the **Create Self-signed Certificate** setting in Tautulli.
- It's from your own certificate authority. On Android, the app doesn't use authorities you installed on the phone.
- It's for a different name. This happens if you connect to `https://192.168.1.10:8181` and the certificate is for `tautulli.example.com`.
- The server sends an [incomplete certificate chain](#incomplete-chain).

If this is your own server and the certificate is self-signed or from your own authority, tap **Trust** and registration continues.

If the certificate is from a public authority such as Let's Encrypt, tap **No** and fix the cause. Either connect with the name that's on the certificate, or repair the chain.

From then on, the app trusts that exact certificate. There's no list of trusted certificates in the app, and deleting the server doesn't remove the trust.

## A certificate renews or changes {#renewals}

If the app accepted your certificate without asking, you don't have to do anything when it renews.

If you tapped **Trust**, the app doesn't trust the new certificate and says "Certificate verification failed". [Register the server again](./setup.md#register-again) and tap **Trust** for the new one.

When this happens every few months, the server is probably sending an [incomplete chain](#incomplete-chain), or the name on the certificate isn't the one in your address. Once you fix that, you won't have to keep registering again.

## The certificate expired {#expired}

The app never connects to a server with an expired certificate, even one you trusted before. It says "TLS/SSL Certificate is Expired", and the fix is to renew the certificate on the server.

If it's a certificate you had to trust, [register the server again](./setup.md#register-again) afterward.

## Incomplete certificate chain {#incomplete-chain}

A public certificate depends on a second one, called an intermediate, and your server has to send both. When it only sends its own, the app on Android doesn't trust it. iPhones, iPads, and most browsers can often find the missing one themselves, so the page may still open fine in a browser.

To check, run this in a terminal on a Mac or Linux computer. Replace the name in both places, and `443` if you use another port:

```
openssl s_client -connect tautulli.example.com:443 -servername tautulli.example.com -showcerts </dev/null
```

Look for `Certificate chain` in the output. A complete chain has an entry `0` and at least one more. An incomplete one only has an entry `0`, and the output says `unable to verify the first certificate`. On a Mac, the last line can still say `Verify return code: 0 (ok)`, which you can ignore.

To fix it, use the certificate file that holds the full chain. With Let's Encrypt, that's usually `fullchain.pem` instead of `cert.pem`. Where you set it depends on what handles `https`:

- For a reverse proxy such as NGINX, change the proxy's certificate setting, then reload the proxy.
- For Tautulli itself, use the **HTTPS Certificate** box under **Settings > Web Interface**. Select **Show Advanced** to see it, then save and restart Tautulli.

Run the command again to make sure it worked.
