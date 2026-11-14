<p align="center">
  <a href="https://astrona.io/courses/certified-kubernetes-network-engineer-ckne">
    <img src="https://astrona.io/courses/certified-kubernetes-network-engineer-ckne/domains/ATS087.svg" alt="ATS087: Observability, part of the Certified Kubernetes Network Engineer course on Astrona" width="100%">
  </a>
</p>

# Observability (ATS087)

Certified Kubernetes Network Engineer (CKNE): Observability, worth 15% of the official curriculum. This course belongs to the [ATP017 training path](https://github.com/astrona-io/ATP017).

Each section has modules with a landing page, reading parts and a summary. Each module has a private playground and a graded lab. Each section ends with a capstone lab and a quiz, and the course ends with a final domain quiz. Technical content remains draft.

## Course Outline

| Section | Official objective | Modules |
| --- | --- | --- |
| 010 | Analyzing Network Health Using Metrics | 4 |
| 020 | Troubleshooting End to End Network Performance with Tracing | 4 |
| 030 | Auditing Traffic with Logs | 4 |

| Section / module | Module | Lab |
| --- | --- | --- |
| 010 / 01 | Network Metrics From Nodes And Pods | Find The Busiest Pod From Network Metrics |
| 010 / 02 | DNS Metrics And Alert Rules | Alert On DNS Failures With A Prometheus Rule |
| 010 / 03 | Proxy, Conntrack And Saturation Metrics | Record The Saturation Signals Of A Node |
| 010 / 04 | Golden Signals, SLO Alerts And Alertmanager | Add A Severity Label And A Duration To A Latency Alert |
| 010 / cap | Capstone | Network Health Metrics Capstone |
| 020 / 01 | Spans And Trace Context | Find A Trace By Its Trace ID |
| 020 / 02 | Finding Slow Hops And Sampling Traces | Find The Slowest Request In Jaeger |
| 020 / 03 | OpenTelemetry Collector Pipelines | Add A Batch Processor To The Jaeger Pipeline |
| 020 / 04 | Context Propagation Through Applications And Proxies | Follow A Trace Context Through Two Proxies |
| 020 / cap | Capstone | Restore Missing Traces At The Gateway |
| 030 / 01 | Auditing DNS Traffic With CoreDNS Logs | Enable And Read CoreDNS Query Logs |
| 030 / 02 | Auditing HTTP Traffic With Envoy Access Logs | Add The Client Address To Gateway Access Logs |
| 030 / 03 | Collecting Logs From Nodes And Pods | Find And Count The Denied Requests In The Proxy Log |
| 030 / 04 | Analysing Logs And Correlating With Traces | Trace One Denied Request Through The Proxy Log |
| 030 / cap | Capstone | Traffic Audit Capstone |

## Author Review

See [curriculum coverage](CURRICULUM.md) and [the course manifest](astrona.yaml). No runtime execution is claimed.

## Hands-On Coverage

This course has 12 ungraded playgrounds and 15 graded labs: one per module and one capstone per section. The labs are marked UNTESTED. They passed static checks (`astrona validate`, `bash -n` and a YAML parse) and have not been run. The tracing and logging labs use `jq` on your machine.

Curriculum source: [official CKNE page](https://training.linuxfoundation.org/kubernetes-network-engineer-program/), checked 2026-10-10.
License: [Apache-2.0](LICENSE). Curriculum objectives retain attribution to
The Linux Foundation and CNCF; see [CNCF curriculum licensing](https://github.com/cncf/curriculum).
