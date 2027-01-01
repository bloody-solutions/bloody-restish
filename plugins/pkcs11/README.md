# Blood PKCS#11 signer

This separate executable implements the Restish v2 CBOR TLS signer protocol. It talks to a local PKCS#11 provider through GnuTLS. The client can be built independently of the signer.

On x86-64 Linux install the GnuTLS development files (`libgnutls28-dev` on Debian or Ubuntu). From the repository root, run `make check-signer`. The output is `build/restish-pkcs11`.

Use a trusted host and a trusted provider. The host can choose native code to load and ask the device to sign digests. Keep the process's stdin private.

The initial CBOR message is a map with `type` set to `init` and a string map named `params`. An example shown as JSON follows.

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

- Specify one token by label or serial. Use `object` to select the matching certificate and private key label. Use a unique pair.
- The PIN comes from the chosen environment variable, defaulting to `PKCS11_PIN`. For devices that require no PIN, set `login_not_supported` to the string `true`.
- After `ready` returns the DER certificate, send `sign` messages with a digest byte string and a hash ID of 5, 6 or 7 for SHA-256, SHA-384 or SHA-512. Use ECDSA, RSA PKCS#1 v1.5 or RSA-PSS with a digest-length salt. Finish with `shutdown`.

Initial verification used a disposable SoftHSM token, a P-256 key and an independently verified ECDSA signature. Physical devices and RSA signing still need integration testing.
