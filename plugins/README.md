# Blood plugins

Bulk and read-only MCP are built into the client. CSV runs in-process or as a separate formatter. The PKCS#11 signer and redaction middleware are separate executables. All five are implemented in Blood.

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

Debug and install execute local files. A plugin runs with your permissions and inherits your environment. Check the source, path and permissions first. Registration stores the absolute path and a BLAKE3 digest. Changes require reinstallation. Keep the executable and its parent directories under your control.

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

The command protocol supports delegated HTTP, API and profile listings, API specifications, read-only configuration, prompts, progress and output. Callbacks run sequentially. The command deadline is five minutes. Pass-through input must be a finite pipe. A raw output chunk is limited to 1 MiB. The host does not install plugins from remote repositories or discover executables on PATH.

## Compatibility checks

A Blood test command ran on both hosts, listed APIs and returned the same structured result, warning and exit status. A second fixture exercised spec loading, auth and both middleware hooks. The redaction plugin masked nested credentials and a configured field on both clients. Coverage of the full protocol remains incomplete.
