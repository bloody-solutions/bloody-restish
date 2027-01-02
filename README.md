# bloody-restish

[![CI](https://github.com/bloody-solutions/bloody-restish/actions/workflows/check.yml/badge.svg)](https://github.com/bloody-solutions/bloody-restish/actions/workflows/check.yml)

Call HTTP APIs, turn OpenAPI operations into commands and check JSON in scripts. The Blood CLI runs without Go or Restish.

**Experimental.** [TLS 1.3](tls/README.md) is the only supported TLS version. The cryptography is unaudited. Do not use in production.

[Architecture · C1 and C2](https://github.com/bloody-solutions/bloody-restish/blob/main/ARCHITECTURE.md) · [Profiles](CONFIG.md) · [Filters and jq subset](FILTERS.md) · [Restish 2.3.0 compatibility and benchmarks](bench/README.md)

## Build and test

Tested on Linux x86-64 with [Blood 0.0.30](https://github.com/anomalyco/blood/releases/tag/v0.0.30), Clang 19, Git and GNU Make. Run `make check` for the CLI or `make -j3 ci` for all packages. `make install` writes to `~/.local/bin`.

The shop example assumes a `getItem` operation on `/items/{id}`.

```
bloody-restish https://example.org/health -S --expect status=200 --expect 'body.ready=true'
bloody-restish api connect shop https://shop.example.org --spec openapi.yaml
bloody-restish shop get-item 42
```

## Script behaviour

- A bare URL uses GET. Fields or piped input select POST. Specify the verb to override it.
- Responses go to stdout and errors to stderr. `-S` hides the body. Failed assertions exit with 1. Unhandled HTTP 3xx, 4xx and 5xx exit with 3, 4 and 5.
- `diff` reports changed JSON paths without values. Equal inputs exit with 0, differences with 1 and invalid input with 2.
- Bodyless GET and HEAD retry transient failures twice. `--rsh-retry-unsafe` can repeat writes. `edit --force` can overwrite concurrent changes.
- JSON arrays follow up to 25 same-origin pages. Buffered responses default to 100 MiB. Collected pages and streams are capped at 8 MiB.
- [Plugins](plugins/README.md) run with your permissions and environment, even during installation. See [PKCS#11](plugins/pkcs11/README.md) and [redaction](plugins/redact/README.md).
- [Bulk push](src/bulk.blood) can delete remote resources. Named operations [cache OAuth tokens](tls/README.md#token-storage-and-logout) by default.
