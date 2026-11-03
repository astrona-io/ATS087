---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# The Kubernetes API Server Audit Log

The logs so far record what applications do. The audit log of the API server records what people and programs do to the cluster: who created, changed or deleted which object, and when. For network work, that means changes to Services, Ingresses, Gateways and NetworkPolicies. This part explains how the audit policy decides what is written.

## Stages

Each request passes through stages. `RequestReceived` happens when the request arrives. `ResponseStarted` happens for long requests such as watches. `ResponseComplete` happens when the response is sent. `Panic` happens when the request fails with a panic.

## Levels

A rule in the audit policy sets a level for matching requests:

- `None`: write nothing.
- `Metadata`: write who, what, when and the result, but not the bodies.
- `Request`: also write the request body.
- `RequestResponse`: also write the response body.

The first rule that matches a request decides its level. Request bodies can hold secrets, so `Metadata` is the safe level for Secrets.

## An example policy

Save this as `audit-policy.yaml` on the control plane node:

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

The kube-apiserver reads it with the flag `--audit-policy-file` and writes events to the file in `--audit-log-path`. Rotation flags such as `--audit-log-maxage`, `--audit-log-maxbackup` and `--audit-log-maxsize` limit the size. A webhook back end can send the events to an outside service instead.

## Try it

<!-- astrona:playground:renew -->

Check whether the API server of the playground has an audit policy:

```sh
kubectl -n kube-system get pod -l component=kube-apiserver -o jsonpath='{.items[0].spec.containers[0].command}'
```

Look in the list for `--audit-policy-file` and `--audit-log-path`. A default kind cluster does not set them, so the audit log is off. On a cluster where they are set, each line of the file is one JSON event with the fields `user`, `verb`, `objectRef` and `responseStatus`.

You now have the three sources for an audit: the access logs of the proxy, the logs of the DNS server, and the audit log of the API.

## Common pitfalls

> [!WARNING]
> An audit policy that logs everything at `RequestResponse` writes Secrets in clear text and fills the disk. Put a specific rule for Secrets at `Metadata` before the general rule. Remember that the first matching rule wins.
