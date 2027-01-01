# bloody-restish

[![CI](https://github.com/bloody-solutions/bloody-restish/actions/workflows/check.yml/badge.svg)](https://github.com/bloody-solutions/bloody-restish/actions/workflows/check.yml)

Call APIs, turn OpenAPI operations into shell commands and check JSON responses in scripts. The CLI, five plugins, tests and [benchmark harness](bench/README.md) are written in [Blood](https://github.com/anomalyco/blood). The executable runs independently of Go and Restish.

**Experimental.** The [TLS 1.3 and cryptography code](tls/README.md) is written in Blood and is unaudited. Do not use it in production.

## Build

Install [Blood 0.0.30](https://github.com/anomalyco/blood/releases/tag/v0.0.30), Clang 19, Git and GNU Make. The first build fetches the locked Blood packages. Tested on x86-64 Linux.

```sh
git clone https://github.com/bloody-solutions/bloody-restish.git
cd bloody-restish
make check
./bloody-restish --help
```

`make install` writes to `~/.local/bin/bloody-restish`. Set `BLOOD_CC` to the absolute path of your Clang executable if needed. Run `make -j3 ci` to check all packages, including the optional signer.

## Check an API in a script

Each `--expect` takes a path and a JSON value. A mismatch exits with 1 and identifies the failing path on stderr. Use `-S` to keep the response body out of logs.

```sh
bloody-restish https://example.org/health -S --expect status=200 --expect 'body.ready=true'
bloody-restish https://example.org/items -f '.body.items | map(.price) | add' -o json
```

Compare saved JSON, live URLs or a pipe. The diff prints changed paths without their values. Try this offline.

```sh
printf '%s\n' '{"price":10,"timestamp":1}' > before.json
printf '%s\n' '{"timestamp":2,"price":12}' | bloody-restish diff before.json - --ignore /timestamp
```

The result is `~ "/price"`. The markers `+`, `-` and `~` mean added, removed and changed. Ignore paths use JSON Pointer syntax. Equal inputs exit with 0, differences with 1 and invalid input with 2.

## Send and edit requests

A bare URL defaults to HTTPS and GET. Shorthand fields or piped input select POST. Specify a verb to override it. Use `-d -` to read stdin explicitly. Repeat `-H` and `-q` for more headers and query parameters.

```sh
bloody-restish api.rest.sh/images -o table --rsh-columns name,format --rsh-sort-by name
bloody-restish post api.rest.sh/post 'user.name: Ada, active: true, tags[]: tea'
bloody-restish get api.rest.sh/get -H 'Accept: application/json' -q 'search=tea & milk'
bloody-restish edit https://example.org/items/42 'price: 5' --dry-run
bloody-restish --stream https://example.org/events -f body.data.name -o lines --rsh-max-items 10
```

`edit` previews changed paths with `--dry-run`. Without it, review the confirmation before a conditional PUT. The client uses ETag or Last-Modified. Only use `--force` when you accept overwriting a resource without a validator. Omit the fields to use an absolute executable path in `EDITOR`.

Use `-c json`, `yaml`, `csv` or `cbor` to encode structured input. Redirecting a single unfiltered response preserves the body bytes. Output formats include raw, JSON, YAML, CBOR, gron, CSV, table, TOON, image, lines and NDJSON. Use `--stream` for live SSE or NDJSON. Finite streams also support record filters with `-o lines` or `-o ndjson`. SSE events expose `event`, `data` and any `id` or `retry`.

JSON arrays follow same-origin next links for up to 25 pages. Use `--rsh-no-paginate` to stop after one. Bodyless GET and HEAD requests follow same-origin redirects by default. Use `--no-follow` to inspect a redirect. HTTP 3xx, 4xx and 5xx responses exit with 3, 4 and 5. Override with `--rsh-ignore-status-code` or check an expected status explicitly.

Use `--cache` for public GETs with explicit freshness. Inspect with `cache info` or clear with `cache clear`. Bodyless GET and HEAD requests retry transient failures twice. Use `--rsh-retry 0` to disable retries. `--rsh-retry-max-wait` caps server-requested delays at 5 minutes by default. `--rsh-retry-unsafe` can repeat writes.

## Connect an API

```sh
bloody-restish api connect shop https://shop.example.org --spec openapi.yaml
bloody-restish shop get-item --help
bloody-restish shop get-item 42
bloody-restish api profile shop staging https://staging.example.org --token-env SHOP_TOKEN
bloody-restish shop get-item 42 -p staging
```

For `/items/{id}`, `getItem` becomes `get-item`. Without an ID use `get-items-id`. The client also reads `x-cli-name` and `x-cli-aliases`. Supply path arguments in template order. A declared query parameter such as `pageSize` becomes `--page-size`. Use `-q pageSize=10` for names that clash with built-in flags.

Without `--spec`, connect and sync check the root response for up to three same-origin `Link` targets with `rel=service-desc`, then try `openapi.json` below the base URL. Supply a local file or same-origin URL for OpenAPI 3.x JSON or YAML. Repeat `--spec` when syncing a custom source. The chosen base takes precedence over servers in the document.

Profiles store only the token variable name. Use `-p` or `RSH_PROFILE` to select one. For OAuth, set `--oauth-token-url URL` and `--oauth-client-id-env CLIENT_ID`. Add `--oauth-client-secret-env CLIENT_SECRET` for client credentials, `--oauth-device-url URL` for device clients or `--oauth-authorize-url URL` for [PKCE](tls/README.md). Named operations cache tokens by default. See [token storage and logout](tls/README.md#token-storage-and-logout).

Read [Restish settings](CONFIG.md) with `config show`. Check `config path` before editing a shared file. Select another with `--rsh-config` or `RSH_CONFIG`. Use `get shop/items -p dev` with a configured API alias.

## Plugins

| Plugin | How to use it |
| --- | --- |
| [Bulk](src/bulk.blood) | In a dedicated directory run `bloody-restish bulk init URL`. Use `bulk status`, `bulk diff` and `bulk pull` to review changes. `bulk push` writes edits to the server. |
| [CSV](src/csv.blood) | Use `-o csv` or pipe data through `csv --encode` and `csv --decode`. The reader returns strings. |
| [MCP](src/mcp.blood) | `bloody-restish mcp serve shop` exposes the connected API's GET and HEAD operations as tools over stdio. |
| [PKCS#11](plugins/pkcs11/README.md) | `make check-signer` builds and tests the Blood signer. Use [mutual TLS](tls/README.md) with a device driver or a PEM key. |
| [Redact](plugins/redact/README.md) | Build with `make redact`, register `./build/restish-redact` and use `--middleware redact` to mask sensitive fields. |

Keep bulk snapshots private. Pull preserves edits. Reset discards them. Explicitly naming a new or missing file on push can create or delete a remote resource. See `bulk --help` first.

Run `make csv-plugin`, then `bloody-restish plugin install ./build/restish-csv` and select `-o plugin:csv`. This registers the executable in place. Reinstall after rebuilding. Install and debug execute local code with your permissions and environment. Use trusted plugins only. See [remote installs and hooks](plugins/README.md).

## Compatibility

This is an independent implementation targeting [Restish 2.3.0](https://github.com/rest-sh/restish/releases/tag/v2.3.0). See [what the comparison suite tests](bench/README.md#cli-compatibility). Full parity is still in progress.

- Choose `--rsh-filter-lang jq` or `shorthand` to override detection. The [native jq subset](FILTERS.md) includes grouping, variables, reductions, functions and updates. It does not cover the full language.
- Buffered responses default to 100 MiB. `--rsh-max-body-size` limits wire and decoded bytes for gzip, deflate and zstd. Explicit `Accept-Encoding` and range requests preserve wire bytes. Collected pages and streams are capped at 8 MiB.
- Blood request defaults and bulk snapshots have their own formats. Bulk runs sequentially. Imported API security schemes require [explicit credential bindings](tls/README.md).
- Only TLS 1.3 is supported. Server verification is mandatory. Shared config support excludes auth handlers, trust management and themes.
- Generate static completions with `shell completion bash`, `zsh` or `fish`. Preview `shell setup zsh --dry-run` before applying with `--yes`.
