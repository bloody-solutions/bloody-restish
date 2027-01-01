# bloody-restish

A [Restish](https://github.com/rest-sh/restish)-inspired CLI for HTTP APIs. The client, plugins and tests are written in [Blood](https://github.com/anomalyco/blood). The executable runs independently of Go and Restish.

```sh
bloody-restish api.rest.sh/types
bloody-restish api.rest.sh/images -o table --rsh-columns name,format
bloody-restish api.rest.sh/example -f 'body.basics.{name,label,profiles}'
```

## Build

Install [Blood 0.0.30](https://github.com/anomalyco/blood/releases/tag/v0.0.30), Clang 19, Git and GNU Make. The first build fetches the locked Blood packages and the AWS-LC library used by Blood's TLS backend. Tested on x86-64 Linux.

```sh
git clone https://github.com/bloody-solutions/bloody-restish.git
cd bloody-restish
make check
./bloody-restish --help
make install
```

The default install path is `~/.local/bin/bloody-restish`. With a versioned Clang executable, set `BLOOD_CC` to its absolute path. To build just the client, run `blood build --release -o ./bloody-restish`.

## Check an API in a script

Each `--expect` takes a path and a JSON value. A mismatch exits with 1 and identifies the failing path on stderr. Use `-S` to keep the response body out of logs.

```sh
bloody-restish https://example.org/health -S --expect status=200 --expect 'body.ready=true'
bloody-restish https://example.org/items -f 'body.items[].{id,label: name}' -o csv
```

Compare saved JSON, live URLs or a pipe. The diff prints changed paths without their values. Try this offline.

```sh
printf '%s\n' '{"price":10,"timestamp":1}' > before.json
printf '%s\n' '{"timestamp":2,"price":12}' | bloody-restish diff before.json - --ignore /timestamp
```

```text
~ "/price"
```

`+` marks additions, `-` removals and `~` changes. Ignore paths use JSON Pointer syntax. Object order is irrelevant, array order matters and numbers retain their spelling. Equal inputs exit with 0, differences with 1 and invalid input with 2.

## Send requests

A bare URL defaults to HTTPS and GET. Shorthand fields or piped input select POST. Specify a verb to override it. Use `-d -` to read stdin explicitly. Repeat `-H` and `-q` for additional headers and query parameters.

```sh
bloody-restish post api.rest.sh/post 'user.name: Ada, active: true, tags[]: tea'
bloody-restish get api.rest.sh/get -H 'Accept: application/json' -q 'search=tea & milk'
bloody-restish links api.rest.sh/
```

A terminal shows status, headers and formatted data. An unfiltered response redirected to a file preserves the body bytes for a single page. Use `-o raw` to disable collection. Other formats include JSON, YAML, CSV, table, lines and NDJSON. The client follows same-origin next links for JSON arrays, up to 25 pages by default. Set `--rsh-no-paginate` to stop after one.

Use `--cache` for public GETs with an explicit freshness lifetime. The cache skips requests with custom headers, queries or custom trust bundles. Inspect it with `cache info` or remove its entries with `cache clear`. Use `--rsh-retry N` to retry transient HTTP statuses on GET, HEAD and OPTIONS without bodies.

HTTP 3xx, 4xx and 5xx responses exit with 3, 4 and 5 respectively. Use `--rsh-ignore-status-code` or check an expected status explicitly. Responses stay on stdout and diagnostics go to stderr.

## Turn OpenAPI operations into commands

```sh
bloody-restish api connect shop https://shop.example.org --spec openapi.yaml
bloody-restish shop --help
bloody-restish shop get-item 42
bloody-restish api profile shop staging https://staging.example.org --token-env SHOP_TOKEN
bloody-restish shop get-item 42 -p staging
```

The example assumes a `getItem` operation at `/items/{id}`. Supply path arguments in template order and use `-q` for query parameters. For operations with bodies, use `-d` or pipe JSON.

Without `--spec`, connect and sync fetch `openapi.json` below the base URL. A local file or same-origin URL can supply an OpenAPI 3.x JSON or YAML document. Repeat `--spec` when syncing a custom source. The chosen base URL takes precedence over servers in the document. `doctor` checks saved connections. `api remove NAME` also deletes that connection's profiles.

Profiles store an environment variable name. Set the token in the environment before selecting the profile. For OAuth 2.0 client credentials, give a request `--oauth-token-url https://auth.example.org/token --oauth-client-id-env CLIENT_ID --oauth-client-secret-env CLIENT_SECRET` and optionally `--oauth-scope`. Both endpoints must use HTTPS. Tokens are obtained per invocation.

## Plugins

| Feature | How to use it |
| --- | --- |
| [Bulk](src/bulk.blood) | In a dedicated directory run `bloody-restish bulk init URL`. Use `bulk status`, `bulk diff` and `bulk pull` to review changes. `bulk push` writes local edits to the server. |
| [CSV](src/csv.blood) | Use `-o csv` or pipe data through `csv --encode` and `csv --decode`. The reader returns string fields. `make csv-plugin` builds the standalone Restish v2 CBOR formatter as `build/restish-csv`. |
| [MCP](src/mcp.blood) | `bloody-restish mcp serve shop` exposes the connected API's GET and HEAD operations as tools over stdio. Tool names preserve the original operation IDs. |
| [PKCS#11](plugins/pkcs11/README.md) | `make check-signer` builds and tests a separate Blood signer for the Restish v2 CBOR TLS signer protocol. It uses GnuTLS and the selected device driver. |

Bulk stores snapshots under `.rshbulk/` and one JSON file per resource. Keep the directory private. Pull preserves local edits. Reset discards them. Push uses update preconditions by default. Explicitly naming a new or missing file can create or delete a remote resource. See `bulk --help` before pushing.

## Compatibility

This is an early independent implementation targeting [Restish v2.3.0](https://github.com/rest-sh/restish/releases/tag/v2.3.0). Full parity is still in progress.

- Filters cover paths, indexes, projections and simple jq-style pipelines. General jq expressions and arbitrary scripts are unsupported.
- The HTTP client buffers responses and finite NDJSON up to 8 MiB. Live SSE, automatic redirects and additional OAuth flows remain open.
- OpenAPI commands require operation IDs. Local configuration and bulk snapshots use bloody-restish's own formats. Bulk runs sequentially.
- Bulk, CSV and MCP are built in. The general third-party plugin host, direct hardware mTLS in the main client, and the upstream interactive editor remain open.
- Generate static completions with `bloody-restish shell completion bash`, `zsh` or `fish`. The command prints a script and leaves shell settings alone.
