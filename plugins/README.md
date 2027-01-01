# Blood plugins

Bulk and read-only MCP are built into the client. CSV runs in-process or as a separate formatter. The PKCS#11 signer and redaction middleware are separate executables. All five are implemented in Blood.

## Installing a release

Only install code you trust. Remote installation runs the downloaded
executable to read its manifest. `--yes` authorises this step.

```sh
bloody-restish plugin install OWNER/REPO NAME --yes
bloody-restish plugin install https://example.org/restish-demo.zip demo --yes --sha256 "$SHA256"
bloody-restish plugin remove demo
```

For GitHub the client selects a single asset from the latest release,
matching `restish-NAME-[VERSION-]OS-CPU`. It requires the asset's SHA-256
digest from the release metadata or a trusted `--sha256` pin. If both are
present they must agree. Direct HTTPS URLs always require a pin. Use
64 hexadecimal digits for the digest of the entire download, including
any compression. A matching digest alone cannot establish publisher identity.

Downloads are limited to 64 MiB. The installer accepts a bare executable,
`.zip`, `.tar.gz` or `.tgz`. An archive must contain one matching
`restish-NAME` executable. The client stores a managed copy and checks its
digest before use. Removal leaves separately installed local files alone.

## Running a trusted plugin

```sh
make csv-plugin signer redact
./bloody-restish plugin debug ./build/restish-csv
./bloody-restish plugin install ./build/restish-csv
./bloody-restish plugin install ./build/restish-redact
./bloody-restish plugin list
./bloody-restish get https://api.example.org/users --middleware redact -o plugin:csv
./bloody-restish plugin remove csv
```

Debug and install run executable files. A plugin runs with your permissions and inherits your environment. Check the source, path and permissions first. Registration stores the absolute path and a BLAKE3 digest. Changes require reinstallation. Keep the executable and its parent directories under your control.

| Restish v2 hook | Selection |
| --- | --- |
| Command | Run the registered command by name. Use long `--rsh-` flags for host options after the command. |
| Formatter | Use `-o plugin:NAME` or `-o plugin:NAME:FORMAT`. |
| Loader | Add `--loader NAME` to `api connect` or `api sync`. The loader returns UTF-8 OpenAPI JSON or YAML. |
| Auth | Add `--auth-plugin NAME` to an HTTPS request. Use `--auth-param-env KEY=ENV` for explicitly declared secret access. |
| Request middleware | Repeat `--middleware NAME` to update headers on the initial request. |
| Response middleware | Use the same flag to process the final buffered response. Try [redact](redact/README.md). |
| TLS signer | Use `--rsh-tls-signer NAME`. See [PKCS#11](pkcs11/README.md) and [mutual TLS](../tls/README.md). |

The host invokes middleware only when explicitly selected. Response middleware can replace a result, drop it or follow one same-origin GET or HEAD per hook. It cannot consume live streams. Credential headers and query strings in callback payloads are masked by default. A request body is included only for a plugin declaring secret access or the final-body feature.

The command protocol supports delegated HTTP, API and profile listings, API specifications, read-only configuration, prompts, progress and output. Callbacks run sequentially. The command deadline is five minutes. Pass-through input must be a finite pipe. A raw output chunk is limited to 1 MiB. Use `plugin install restish-NAME` for an explicit lookup in absolute PATH directories.

## Compatibility checks

A Blood test command ran on both hosts, listed APIs and returned the same structured result, warning and exit status. A second fixture exercised spec loading, auth and both middleware hooks. The redaction plugin masked nested credentials and a configured field on both clients. Coverage of the full protocol remains incomplete.
