# Filtering responses

Use `-f` to select a value. A leading dot normally selects jq. A path
starting with `body` selects shorthand. To remove ambiguity, pass
`--rsh-filter-lang jq` or `--rsh-filter-lang shorthand`.

Given a response body of `{"items":[{"price":2},{"price":3}]}`, both
commands below read the prices. The first prints a line per item. The
second prints the sum, `5`.

```sh
bloody-restish https://example.org/items -f 'body.items.price' -o lines
bloody-restish https://example.org/items -f '.body.items | map(.price) | add' -o json
```

## Shorthand

`body.items[].price` and `body.items.price` project the field across the
array. Missing fields are omitted from this projection. An explicit JSON
`null` keeps its position. A missing single field gives `null` in the
response. An assertion like `--expect 'body.price=null'` still requires
that field to exist.

Use `body.items[price > 2].price` to filter by a comparison. The shorthand
slice `body.items[0:1]` includes both items. The jq slice
`.body.items[0:1]` includes only the first item.

## Native jq subset

The input has six top-level fields. `.body` holds the decoded response,
`.status` is numeric, `.headers` uses the first value per header and
`.headers_all` holds arrays. `.links` maps Link relations to resolved
URLs. `.proto` reports the client's HTTP/1.1 request protocol. The
transport does not expose the peer's protocol version or synthesise
Restish's timing headers.

```sh
bloody-restish https://example.org/items -f '.headers_all["X-Trace"]'
bloody-restish https://example.org/items -f '.body.items[] | select(.price < 10) | .name' -o lines
bloody-restish https://example.org/items -f '.body.items | group_by(.group) | map({group: .[0].group, total: (map(.price) | add)})'
```

An empty result stream becomes `null`, one result becomes a single value
and several results become an array. Use brackets around a pipeline to
always return an array. On linked pages filters run once per item by
default. Use `--rsh-collect` for operations on the combined array.

The evaluator handles field access, iteration, optional paths, slices,
arrays, objects, pipes, comma, `//`, comparisons, arithmetic, boolean
operators, mapping, grouping, sorting, reductions such as `add`, type
selectors, conversions and common text functions. It also supports `as`,
`if`, `reduce`, `foreach`, `def`, `try` and `catch`, string interpolation,
simple assignments, `del` and `range`.

```sh
bloody-restish get https://example.org/items --rsh-filter-lang jq -f 'reduce .body.items[] as $x (0; . + $x.price)'
bloody-restish get https://example.org/items --rsh-filter-lang jq -f 'def total(f): map(f) | add; .body.items | total(.price)'
```

Modules, destructuring, multi-valued function arguments and complex update
paths remain incomplete. Decimal arithmetic uses double precision. Expressions are
limited to 4,096 bytes with additional limits on nesting, work and results.

See the [comparison cases](bench/cases.blood),
[additional expressions](bench/extra.blood) and [language examples](bench/language.blood) for tested examples.
