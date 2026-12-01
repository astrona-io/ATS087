# The Kubernetes API Server Audit Log

Application logs record what workloads do. They do not record who changed a NetworkPolicy or deleted a Service. Every such change goes through the Kubernetes API server, and the API server can write an audit log: who created, changed or deleted which object, when, and with what result.

On this page, you learn how an audit policy decides what the API server writes, and you check whether your playground has the audit log turned on.

## Stages

Each request to the API server passes through stages, and the API server can write an audit event at each of them:

- `RequestReceived`: the request has arrived.
- `ResponseStarted`: the response headers are sent, but not the body yet. This stage only exists for long requests, such as watches.
- `ResponseComplete`: the response is sent.
- `Panic`: the request failed with a panic in the API server.

## Levels

An audit policy is a list of rules. Each rule matches some requests and sets a level for them:

- `None`: write nothing.
- `Metadata`: write who, what, when and the result, but not the request or response body.
- `Request`: also write the request body.
- `RequestResponse`: also write the response body.

The first rule that matches a request decides its level, so the order of the rules matters. Request and response bodies can hold secret values. `Metadata` is the safe level for Secrets.

## An example policy

This example policy shows how the rules work together:

```yaml
apiVersion: audit.k8s.io/v1
kind: Policy
omitStages:
- RequestReceived
rules:
- level: None
  resources:
  - group: ""
    resources: ["events"]
- level: RequestResponse
  resources:
  - group: "networking.k8s.io"
    resources: ["networkpolicies"]
- level: Metadata
```

`omitStages` drops the `RequestReceived` stage, so each request writes fewer events. The first rule writes nothing for Events, which are frequent and rarely useful in an audit. The second rule writes the full request and response for NetworkPolicies, so you can see exactly what changed. The last rule has no match conditions, so it catches every other request at `Metadata`.

The kube-apiserver reads the policy file named by the flag `--audit-policy-file`. It writes the events to the file named by `--audit-log-path`, one JSON event per line. The flags `--audit-log-maxage`, `--audit-log-maxbackup` and `--audit-log-maxsize` rotate that file. A webhook back end can send the events to an outside service instead of a file.

## Checking the API server flags

The API server of a `kind` cluster runs as a static pod in `kube-system`. Read its command line to see whether an audit policy is set:

```sh
kubectl -n kube-system get pod -l component=kube-apiserver -o jsonpath='{.items[0].spec.containers[0].command}'
```

Look in the list for `--audit-policy-file` and `--audit-log-path`. A default `kind` cluster does not set them, so its audit log is off. On a cluster where they are set, each line of the audit file is one JSON event with fields such as `user`, `verb`, `objectRef` and `responseStatus`.

You now have the main sources for a network audit: the DNS server's query log, the proxy's access log, and the API server's audit log of changes. Collecting them is half the work. The other half is reading them together to answer a question.

## Common pitfalls

> [!WARNING]
> A policy that writes everything at `RequestResponse` writes the values of Secrets in clear text and fills the disk fast. Put a rule for Secrets at `Metadata` before any broader rule, because the first matching rule wins.
