# CLI benchmarks

Bloody Restish had lower median and p95 times on all four workloads in
this run. Starting a process accounts for much of the difference on small
requests. The largest request also exposed a weakness in Bloody Restish.
Its p95 was 2.6 times its median, compared with 1.7 times for Restish.

We wanted to reduce the wait for a single command in a shell script. We
measured elapsed time from process launch through exit and output capture.
The GET cases also include serving the response and selecting the last ID.
These timings say little about remote APIs where network delays dominate.

## Results

All times are in microseconds per invocation. Lower is faster.

| Workload | Bloody Restish median | Restish median | Bloody Restish p95 | Restish p95 |
| --- | ---: | ---: | ---: | ---: |
| `--version` | 1,067 | 21,226 | 1,766 | 53,515 |
| GET and filter 1 item | 1,310 | 18,876 | 2,309 | 27,419 |
| GET and filter 1,000 items | 1,623 | 20,396 | 3,394 | 34,295 |
| GET and filter 100,000 items | 21,102 | 132,537 | 54,922 | 219,730 |

- Bloody Restish 0.1.0, release build with Blood 0.0.30 and Clang 19.1.7.
- [Restish 2.3.0](https://github.com/rest-sh/restish/releases/tag/v2.3.0), Linux x86-64 release binary.
- Shared Linux 6.18.64 VM running Debian 13 on an AMD EPYC 9V45.
  The VM reported 9 logical CPUs and 9.7 GiB of RAM.

## Reproduce

Use the two versions above and start in the repository root.

```sh
blood build --release -o ./bloody-restish
mkdir -p build
cd bench
blood check
blood lint
blood test
blood build --release -o ../build/bench
cd ..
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
