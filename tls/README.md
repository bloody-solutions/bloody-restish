# TLS and authentication

Blood 0.0.30 describes its TLS and cryptography as early pre-alpha and unaudited. Do not use this client for production. The client negotiates TLS 1.3 only. Certificate and hostname verification are mandatory.

## Build and inspect

Use `make` from the repository root. This verifies the locked dependencies and assembles a local workspace in `build/native`. The pinned TLS client normally declines requests for client authentication. The [build step](../prepare/patch.blood) adds a [Blood signing service](client_auth.blood) to the verified handshake and exposes the certificates supplied by the server. It checks every insertion point and leaves cached packages unchanged. The upstream [licence](LICENSE) applies to Blood's TLS implementation.

Bare `blood build` uses the stock provider. It supports ordinary HTTPS and remote expiry checks, without the client certificate or remote chain extensions.

```sh
./bloody-restish cert api.example.org --warn-days 30 -o json
./bloody-restish cert file:chain.pem
./bloody-restish get https://api.example.org --rsh-ca-cert trust.pem
```

The supplied chain may include extra certificates. The verified path length excludes the trust anchor. Local PEM inspection does no trust verification. A warning exits with 1. A failed handshake or invalid input exits with 2. A custom trust bundle replaces system roots for one invocation.

## Mutual TLS

For a local identity, supply a leaf-first PEM certificate chain and an unencrypted PEM key. Protect the file permissions. Use regular files, without symlinks.

```sh
./bloody-restish get https://api.example.org \
  --rsh-client-cert client-chain.pem --rsh-client-key client.key
```

For a token, install the trusted vendor module separately. The [Blood PKCS#11 plugin](../plugins/pkcs11/README.md) calls the module directly. This example uses a terminal PIN prompt or an existing environment variable. Never put a PIN in the command line.

```sh
make signer
./bloody-restish plugin install ./build/restish-pkcs11
./bloody-restish get https://api.example.org \
  --rsh-tls-signer pkcs11 \
  --rsh-tls-signer-param module=/absolute/path/to/provider.so \
  --rsh-tls-signer-param token_label=Demo \
  --rsh-tls-signer-param object=client \
  --rsh-tls-signer-param pin_env=PKCS11_PIN
```

The client asks for a signature only after authenticating the server and receiving a certificate request. It checks the signature against the leaf key before sending it. The signer sends a single leaf and can negotiate P-256, P-384 or RSA-PSS. The server must know any missing issuers. Client identities are scoped to a request or a remote certificate check. They disable caching and cannot be shared with a separate OAuth endpoint.

PEM and SoftHSM P-256 identities completed TLS 1.3 against a local test server that required client certificates. An untrusted server, a mismatched key and a missing identity all failed. No physical device was tested.

## OAuth and bindings

Public clients can use an authorisation code with PKCE and a temporary loopback callback. The provider must allow a dynamic port at `http://127.0.0.1:PORT/callback`. Open the printed link manually. The authorisation URL must use HTTPS and have no existing query. Increase the timeout to allow time for sign-in.

```sh
./bloody-restish get https://api.example.org -t 3m \
  --oauth-client-id-env CLIENT_ID --oauth-scope read \
  --oauth-authorize-url https://login.example.org/authorize \
  --oauth-token-url https://login.example.org/token
```

## Token storage and logout

Use `--oauth-device-url URL` instead of `--oauth-authorize-url` for a device
grant. For client credentials, supply `--oauth-client-secret-env CLIENT_SECRET`
instead. The default method is `client_secret_basic`. Select
`--oauth-auth-method client_secret_post` for a provider that requires it.
Repeat `--oauth-param KEY=VALUE` for extra grant parameters such as an
audience. Keep secrets out of command-line arguments.

Named operations cache OAuth tokens automatically. Direct URL requests
and Restish aliases require `--oauth-cache NAME` to opt in. Profile, API
origin, token endpoint, client and scope are part of the cache key. Access
and refresh tokens are **plaintext** in `bloody-restish/oauth` under the
configuration root. The directory uses mode 0700 and records use 0600.
Use `--no-oauth-cache` to keep credentials in memory for one invocation.

The client refreshes public grants within 30 seconds of expiry and repeats
client credentials grants as needed. A rejected buffered GET or HEAD can
trigger one new authentication attempt. Streams and requests with hooks
are never replayed this way. Replaying a write requires `--rsh-retry-unsafe`.
Avoid concurrent refreshes of one rotating grant. Logout clears local
records without revoking tokens at the provider.

```sh
bloody-restish api auth logout shop
bloody-restish api auth logout shop -p dev
bloody-restish api auth logout shop --all-profiles
```

## Explicit bindings

For a connected API, bind a header API key or bearer scheme explicitly. OAuth and OpenID Connect bindings use an existing bearer token. Only the environment variable name, destination and scheme metadata are saved. Inspection reports whether the variable is set. Use `-p NAME` for a saved profile.

```sh
./bloody-restish api auth add shop PartnerKey --token-env SHOP_KEY
./bloody-restish api auth inspect shop
./bloody-restish shop get-item 42 --rsh-auth PartnerKey
./bloody-restish api auth remove shop PartnerKey
```

Join multiple scheme names with `+`. Rebind after changing a scheme or destination. Bound credentials cannot be combined with a server override, caching, header previews, middleware or an auth plugin.
