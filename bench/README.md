# CLI compatibility and benchmarks

## CLI compatibility

The pre-change Blood build passed 36 of the 116 cases. The updated
Blood build and Go Restish 2.3.0 each passed 116 of 116. The tests cover
[HTTP methods, status codes and jq](cases.blood), [operator and stream
semantics](extra.blood), [shorthand, gzip, deflate, SSE and NDJSON](content.blood).

```sh
make check-fixtures
make compare RESTISH=/absolute/path/to/restish
```

The first command runs offline in CI. The second runs both executables
against the same expected results on loopback. Each gets an isolated
temporary home. The harness checks the HTTP request line, process exit
code and stdout. It compares JSON values independent of whitespace and
object key order, preserving number spelling and array order. Raw, lines
and NDJSON output must match byte for byte.

These are selected examples. They do not establish compatibility for the
entire jq language, diagnostic text, configuration, TLS, OAuth or plugins.
The Blood client does not invoke Restish or an external jq executable.

## Timing

Bloody Restish had lower median and p95 times on the four workloads below.
The 100,000-item case took 23.1 ms at the median and 40.1 ms at p95 for
Bloody Restish. The Go client took 161.9 ms and 362.8 ms respectively.

We wanted to reduce the wait for a single command in a shell script. We
measured elapsed time from process launch through exit and output capture.
The GET cases also include serving the response and selecting the last ID.
These timings say little about remote APIs where network delays dominate.

## Results

All times are in microseconds per invocation. Lower is faster.

| Workload | Bloody Restish median | Restish median | Bloody Restish p95 | Restish p95 |
| --- | ---: | ---: | ---: | ---: |
| `--version` | 1,011 | 18,563 | 1,516 | 31,582 |
| GET and filter 1 item | 1,559 | 23,410 | 3,840 | 86,658 |
| GET and filter 1,000 items | 1,619 | 19,603 | 2,884 | 23,529 |
| GET and filter 100,000 items | 23,120 | 161,919 | 40,136 | 362,760 |

These are single-run results on shared hardware. On an earlier run Go
Restish hit the harness timeout on the largest input. The table shows
the latest complete run.

- Bloody Restish 0.1.0, release build with Blood 0.0.30 and Clang 19.1.7.
- [Restish 2.3.0](https://github.com/rest-sh/restish/releases/tag/v2.3.0), Linux x86-64 release binary.
- Shared Linux 6.18.64 VM running Debian 13 on an AMD EPYC 9V45.
  The VM reported 9 logical CPUs and 9.7 GiB of RAM.

## Reproduce

Use the two versions above and start in the repository root.

```sh
make bloody-restish build/bench
./build/bench ./bloody-restish /absolute/path/to/restish
```

The Blood harness serves JSON on a free IPv4 loopback port. Each tool
receives the same command, temporary home, environment and response body.
For the 1,000-item case the command is
`get http://127.0.0.1:PORT/items -f 'body.items[999].id' -o json`.
The other cases change only the array length and index.

Each workload runs three warm-ups and 31 measured invocations per tool,
alternating which tool runs first. The harness checks every exit status and
trimmed output. It reports the 16th and 30th sorted times, rounded down to
whole microseconds. The fixture sends `Cache-Control: no-store`. There is
no DNS lookup, TLS handshake or external API involved.
