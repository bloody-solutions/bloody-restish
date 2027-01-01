# restish-redact

Mask common credential fields and response headers before filtering or displaying a JSON response. This standalone Blood plugin implements the Restish v2 `response-middleware` hook. It leaves outgoing requests alone.

## Try it

From the repository root, build and register the plugin. Replace the example URL with a JSON endpoint you trust.

```sh
mkdir -p build
(cd plugins/redact && blood build --release -o ../../build/restish-redact)
./bloody-restish plugin install ./build/restish-redact
./bloody-restish get https://example.test/items --middleware redact -o json
BLOODY_REDACT_FIELDS=email,phone ./bloody-restish get https://example.test/items --middleware redact -o json
```

With the last command, `{"id":7,"email":"user@example.test","auth":{"token":"demo"}}` becomes `{"id":7,"email":"[REDACTED]","auth":"[REDACTED]"}`.

Run `./bloody-restish plugin remove redact` to unregister it. Reinstall after rebuilding. Restish 2.3.0 runs installed response middleware automatically. Use an isolated configuration when testing it there.

## What gets masked

- Matches replace the entire value with `[REDACTED]`, including nested arrays and objects.
- Matching ignores ASCII case, spaces, dots, underscores and hyphens.
- Default suffixes include `password`, `passphrase`, `token`, `secret`, `secretKey`, `apiKey`, `privateKey`, `accessKey`, `authorization` and `cookie`.
- Exact names include `passwordHash`, `passwd`, `pin`, `otp`, `jwt`, `session`, `sessionId`, `credentials`, `apiKeyId`, `accessKeyId`, `auth` and `bearer`.
- `BLOODY_REDACT_FIELDS` adds comma-separated exact names to both body and header matching. Defaults always apply.

The plugin processes objects, arrays and empty or null bodies. It rejects top-level text, numbers, booleans and opaque binary input. Each CBOR message is limited to 16 MiB, 64 levels and 500,000 items.

A secret in a URL, free text, an unknown field or a log may still appear. Review output before sharing. The host and any earlier middleware see the original response.

## Offline checks

Run `blood check && blood lint && blood test --engine native` in this directory. The tests cover discovery, nested keys, custom fields, headers, unchanged responses and malformed input.
