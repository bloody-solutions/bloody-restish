- Before starting work, read and follow the [Bloody Solutions guidelines](https://github.com/bloody-solutions/.github/blob/main/AGENTS.md).
- If offline, use `AGENTS.md` from a local clone of `bloody-solutions/.github`.

This is a Blood package (`package.blood` + `.blood` files).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits (both auto-sync disk).

## Scope

- Implement the client, plugins, tests and benchmarks in Blood.
- Use Restish 2.3.0 as a behavioural reference and benchmark peer.
- Keep the client independent of the Restish executable and Go.
- Keep each file at 100 lines or fewer, including comments and blank lines.
- Add a test for each change and update the relevant examples.
- Keep the compatibility notes accurate. State limits that affect scripts.

## Checks

- Use Blood 0.0.30 and Clang 19.
- Run `make check` for the client and built-in plugins.
- Run `make -j3 ci` for the full check. Use `make` for builds with client authentication.
- Keep tests offline. Use Blood's fake layers or a loopback service.
- Compare timings using [the same benchmark](bench/README.md) when changing performance.
- Keep response data on stdout and diagnostics on stderr. Never log tokens or PINs.

## Repository conventions

- Inherit PR and issue templates from [the organisation](https://github.com/bloody-solutions/.github/tree/main/.github).
- Pin the shared workflow in `.github/workflows/check.yml`. Keep project checks in Make.
- Run independent packages concurrently and reuse existing build outputs.
- Only cache public dependencies. Keep keys, tokens and local state out of the repo.
