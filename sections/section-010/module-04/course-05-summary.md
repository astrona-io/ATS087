---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Summary

Latency, traffic, errors and saturation are the four golden signals of a service. For CoreDNS they map to the request duration histogram, the request counter, the response code label and the load on the pods. Deciding which response codes are errors is a design choice, and `NXDOMAIN` is usually a signal about clients, not a fault of the server.

An alert rule has an expression, a `for` time, labels and annotations. The alert is pending while the `for` time runs and firing afterward. The `severity` label decides how Alertmanager routes it.

A service level objective turns a guessed threshold into a target. The error budget is the failure the target allows, and the burn rate is how fast it is used. Alerts on burn rate, with a long and a short window, find real losses and stay quiet for small ones.

Alertmanager groups alerts, routes them by labels to receivers, and supports silences and inhibition. Prometheus lists its Alertmanagers in the `alerting` configuration.

- A pending alert does not reach Alertmanager.
- The first matching child route sends the alert, unless `continue` is true.
- A burn rate of 1 uses the whole error budget exactly over the SLO period.

<!-- astrona:playground:destroy -->
