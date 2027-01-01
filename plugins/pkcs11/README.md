# Blood PKCS#11 signer

This Blood executable implements the Restish v2 `tls-signer` hook. It calls a trusted PKCS#11 driver directly through `C_GetFunctionList`. The token signs the digest. The plugin reads the certificate and key metadata, never the private key.

On x86-64 Linux, run `make check-signer` from the repository root. This builds `build/restish-pkcs11` and runs the offline tests. The build needs no PKCS#11 headers or extra cryptography libraries. At runtime, install your token's driver with the standard LP64 ABI.

## Configuration

Only accept init messages from a trusted host. It chooses the native driver and can request signatures. Keep stdin and the driver path private to that host.

The example shows the CBOR init message as JSON.

```json
{
  "type": "init",
  "params": {
    "module": "/absolute/path/to/provider.so",
    "token_label": "Demo",
    "object": "client",
    "pin_env": "PKCS11_PIN"
  }
}
```

- Use string values in `params`. Set `module` or `path` to an absolute path. Otherwise the signer checks `PKCS11_MODULE_PATH`, then common OpenSC paths.
- Choose one token by `token_label` (`label`), `token_serial` (`serial`) or decimal `slot`. Omit the selector when only one token is present.
- Use `object` to select a certificate by label. The signer requires a single certificate and key pair with a shared, non-empty `CKA_ID`.
- Prefer a controlling terminal or `pin_env` over a saved PIN. The signer checks `pin` first, then the named environment variable (default `PKCS11_PIN`), then prompts on `/dev/tty` with echo disabled.
- For devices that require no login, set `login_not_supported` to the string `true`.

## Protocol

Send a sequence of CBOR maps over stdin. Each input message is limited to 64 KiB. Read replies on stdout and diagnostics on stderr.

1. Send `init` and read the `ready` message containing the DER leaf `certificate`.
2. Send `sign` with a byte string `digest` and integer `hash`. Use 5 for SHA-256, 6 for SHA-384 or 7 for SHA-512.
3. For ECDSA omit `padding`. For RSA use `pkcs1v15` (default) or `pss`. For PSS, omit `salt_length`, use -1 or specify the digest length in bytes.
4. Read `signature` or `error`. Repeat signing as needed. Send `shutdown` to close the session.

SoftHSM checks covered P-256 with SHA-256, P-384 with SHA-384, P-521 with SHA-512 and RSA-2048 with both padding modes and all three hashes. All nine signatures passed independent verification. The signer supports more algorithms than the TLS 1.3 client can negotiate. Physical devices remain untested.
