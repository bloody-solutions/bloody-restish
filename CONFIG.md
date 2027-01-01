# Using a Restish configuration

Use `bloody-restish config path` to see the active file. On a fresh
installation this is `$XDG_CONFIG_HOME/restish/restish.json`, with
`$HOME/.config` as the fallback root. This is a shared file. Changes can
affect Go Restish too. To try the examples in a separate file, set
`RSH_CONFIG` to an absolute path or pass `--rsh-config FILE`.

```sh
export RSH_CONFIG="$PWD/demo.json"
bloody-restish config set 'apis.shop.base_url: https://api.example.org/v1'
bloody-restish config set 'apis.shop.profiles.dev.base_url: https://dev.example.org/v1'
bloody-restish config set 'apis.shop.profiles.dev.headers: ["X-Stage: development"]'
bloody-restish config set 'apis.shop.profiles.dev.query: [limit=10]'
bloody-restish config set 'cache.max_size: 32MiB'
bloody-restish config show -o json
bloody-restish get shop/items -p dev
```

The last command sends a GET to `https://dev.example.org/v1/items?limit=10`
with the configured header. Use `-p` or `RSH_PROFILE` to select a profile.
Without either, `default` applies. Command-line headers take precedence.
Extra query parameters are appended. A literal URL can match the longest
configured base path. A profile cannot move a literal URL to another origin.

Use `get shop` to request the alias itself. A bare `shop` lists operations
for a local OpenAPI connection created with `api connect`. These two forms
use different stores. Use `--cache` to enable caching for eligible GETs.
`cache.max_size` bounds disk usage and accepts units such as MB or MiB.

## Limits

The shared file supports JSON with comments and trailing commas. Targeted
edits preserve unrelated settings. The client reads API bases, profile
bases, header and query lists and the cache quota. It rejects unsupported
profile settings and credential-like fields in those lists. It does not
run auth handlers or commands from this file. Keep the file private and
review `config show` before sharing its output. Redaction uses field names
and cannot recognise every secret.

## Blood request defaults

The search order is `--rsh-config`, `RSH_CONFIG`, the existing Blood
`bloody-restish/settings/defaults.json` and finally `restish/restish.json`
under the configuration root. Blood request defaults use a separate schema.
To keep them alongside Restish settings, give them a separate filename.

```sh
bloody-restish config set 'timeout: 10s, retry: 1' --rsh-config ./defaults.json
bloody-restish get https://example.org --rsh-config ./defaults.json
```

Explicit request flags override those defaults. A request specifying a file
that does not exist fails. Use `config set` to create it first.
