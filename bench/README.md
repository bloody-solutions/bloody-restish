# CLI benchmarks

Bloody Restish had lower median and p95 times on all four workloads in
the completed run. The 1,000-item case showed the most variation for
Bloody Restish, with p95 at 3.3 times the median. Restish measured 2.0
times its median on that case.

We wanted to reduce the wait for a single command in a shell script. We
measured elapsed time from process launch through exit and output capture.
The GET cases also include serving the response and selecting the last ID.
These timings say little about remote APIs where network delays dominate.

## Results

All times are in microseconds per invocation. Lower is faster.

| Workload | Bloody Restish median | Restish median | Bloody Restish p95 | Restish p95 |
| --- | ---: | ---: | ---: | ---: |
| `--version` | 1,114 | 20,949 | 1,666 | 29,234 |
| GET and filter 1 item | 1,382 | 18,787 | 2,248 | 27,013 |
| GET and filter 1,000 items | 1,858 | 22,443 | 6,116 | 45,927 |
| GET and filter 100,000 items | 23,784 | 142,087 | 31,401 | 377,140 |

These are single-run results on shared hardware. A second run stopped
during the largest workload when Restish reached the harness timeout.
The table excludes that incomplete run.

- Bloody Restish 0.1.0, release build with Blood 0.0.30 and Clang 19.1.7.
- [Restish 2.3.0](https://github.com/rest-sh/restish/releases/tag/v2.3.0), Linux x86-64 release binary.
- Shared Linux 6.18.64 VM running Debian 13 on an AMD EPYC 9V45.
  The VM reported 9 logical CPUs and 9.7 GiB of RAM.

## Reproduce

Use the two versions above and start in the repository root.

```sh
make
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
