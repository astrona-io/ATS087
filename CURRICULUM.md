# Curriculum Coverage

Exam: Certified Kubernetes Network Engineer (CKNE). Domain: Observability (15%).
Source: [official curriculum](https://training.linuxfoundation.org/kubernetes-network-engineer-program/), checked 2026-10-10.
Objectives are attributed to The Linux Foundation and CNCF. Teaching structure is independently authored and does not add official requirements.

| Section | Official objective | Modules |
| --- | --- | --- |
| 010 | Analyzing Network Health Using Metrics | 2 |
| 020 | Troubleshooting End to End Network Performance with Tracing | 2 |
| 030 | Auditing Traffic with Logs | 2 |

| Section / module | Module | Lab |
| --- | --- | --- |
| 010 / 01 | Network Metrics From Nodes And Pods | Find The Busiest Pod From Network Metrics |
| 010 / 02 | DNS Metrics And Alert Rules | Alert On DNS Failures With A Prometheus Rule |
| 010 / cap | Capstone | Network Health Metrics Capstone |
| 020 / 01 | Spans And Trace Context | Find A Trace By Its Trace ID |
| 020 / 02 | Finding Slow Hops And Sampling Traces | Find The Slowest Request In Jaeger |
| 020 / cap | Capstone | Restore Missing Traces At The Gateway |
| 030 / 01 | Auditing DNS Traffic With CoreDNS Logs | Enable And Read CoreDNS Query Logs |
| 030 / 02 | Auditing HTTP Traffic With Envoy Access Logs | Add The Client Address To Gateway Access Logs |
| 030 / cap | Capstone | Traffic Audit Capstone |

Question banks are YAML files next to the sections and are listed in the manifest as quiz entries with a pass score of 70, plus a final domain quiz. Private playgrounds and graded labs are included. Live verification is recorded separately, and the labs are untested.

## Hands-On Coverage

This course has 6 ungraded playgrounds and 9 graded labs: one per module and one capstone per section. The labs are marked UNTESTED. They passed static checks (`astrona validate`, `bash -n` and a YAML parse) and have not been run.
