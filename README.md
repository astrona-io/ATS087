<p align="center">
  <a href="https://astrona.io/courses/certified-kubernetes-network-engineer-ckne">
    <img src="https://astrona.io/courses/certified-kubernetes-network-engineer-ckne/domains/ATS087.svg" alt="ATS087: Observability, part of the Certified Kubernetes Network Engineer course on Astrona" width="100%">
  </a>
</p>

# Certified Kubernetes Network Engineer (CKNE) - Observability (ATS087)

Learn to see what happens on the network of a Kubernetes cluster. This course covers the Observability domain of the Certified Kubernetes Network Engineer (CKNE) exam, which is 15% of the score.

You read how each tool works, try it in your own playground, and then prove it in a graded lab. Take the course on [Astrona](https://astrona.io/courses/certified-kubernetes-network-engineer-ckne).

## What you will learn

**Network health with metrics.** Read node, pod, CoreDNS, kube-proxy and conntrack metrics in Prometheus, and turn them into rules and alerts.

- Network Metrics From Nodes And Pods
- DNS Metrics And Alert Rules
- Proxy, Conntrack And Saturation Metrics
- Golden Signals, SLO Alerts And Alertmanager

**End-to-end tracing.** Follow a request through proxies and services with OpenTelemetry and Jaeger.

- Spans And Trace Context
- Finding Slow Hops And Sampling Traces
- OpenTelemetry Collector Pipelines
- Context Propagation Through Applications And Proxies

**Traffic auditing with logs.** Audit DNS queries, HTTP requests and network flows.

- Auditing DNS Traffic With CoreDNS Logs
- Auditing HTTP Traffic With Envoy Access Logs
- Collecting Logs From Nodes And Pods
- Analysing Logs And Correlating With Traces
- Auditing Network Flows With Hubble

## How the course works

- **Reading pages** explain one idea at a time, with real commands and output.
- **Playgrounds** are private, ungraded kind (Kubernetes in Docker) clusters for following along. The Prometheus, Jaeger and Hubble user interfaces open as browser tabs.
- **Labs** give you an exam-style task in a fresh environment and grade the result.
- **Knowledge checks** close each module with a short quiz.

You start playgrounds and labs with the `astrona` CLI, and work in a browser workspace with a terminal ready to use.

## Contributing

Found a mistake or want to improve something? See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Created by Astrona.io. Course content is licensed under [CC BY-NC-SA 4.0](LICENSE-CONTENT), and code under [AGPL v3](LICENSE). See [NOTICE](NOTICE) for details.
