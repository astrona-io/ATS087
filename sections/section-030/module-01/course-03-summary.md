---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Summary

CoreDNS is configured by the Corefile, which a cluster stores in the ConfigMap `coredns` in `kube-system`. A plugin named `log` in the server block writes one line per query to the standard output of the CoreDNS pods, where `kubectl logs` reads it.

## What you learned

The default log line holds the client address and port, the query ID, the type, the class, the name with a trailing dot, the protocol, the response code, the answer size and the duration. The client address ties a query to the pod that sent it. A client address is not a pod name, so you match it with the pod IP list and with the time of the line.

The `log` plugin has a block form with a `class` option. The classes are `success`, `denial`, `error` and `all`, and the default is `all`. With `class denial` only failed lookups are written, which keeps the log small. The `reload` plugin checks the Corefile at an interval and loads a changed file, and a mounted ConfigMap also takes time to update, so a change can need about two minutes to take effect.

- Enable logging by adding `log` to the server block.
- A name in the log has a trailing dot.
- NXDOMAIN lines show names that do not exist and the pod that asked for them.
- Wait for the reload before you read new lines.

<!-- astrona:playground:destroy -->
