# Auditing HTTP Traffic With Envoy Access Logs

When a proxy denies a request, an audit asks three questions: who sent it, what did it ask for, and what was the answer. The proxy that carries the traffic is the best place to record this, because it sees every request, including the ones it answers itself.

Envoy is a proxy that receives HTTP requests and forwards them according to its configuration. Envoy writes an access log: one line for each request it handles. But a log is only as useful as its format. The default format of Envoy leaves out the field an audit needs most, the address of the client.

In this module, you read the access log of an Envoy proxy, see why its default format cannot name the client, and switch to a JSON format that records the client address and that a tool can filter.

## What you will learn

After this module, you can:

- describe the access logger of an Envoy listener and where it writes its lines;
- explain why the default text format cannot identify the client;
- write a `json_format` with the client address, the method, the path and the response code;
- explain why a changed Envoy configuration needs a restart in this setup;
- find denied requests and their client in the log.

## How the module is laid out

You start with **Envoy Access Logs And Formats**, which explains access loggers, the default text format, the format operators and the response flags. **JSON Logs For An Audit** then switches the log to JSON, applies the change with a restart and uses `jq` to find the client of the denied requests.

## Before you start

You should know pods, Deployments, ConfigMaps and `kubectl logs`. A ConfigMap is a Kubernetes object that stores configuration files, which pods can mount as files. You do not need to know Envoy: the parts explain each setting you use.

## Your playground

Your playground is a single-node `kind` cluster that runs Kubernetes v1.35. One Envoy proxy sits in front of a web server, and two clients send requests to it:

| Namespace | Object | What it is |
| --- | --- | --- |
| `starfleet` | Deployment `edge` and ConfigMap `edge-envoy` | The Envoy proxy and its configuration |
| `starfleet` | Deployment `probe` | The web server behind the proxy |
| `starfleet` | Deployment `fetcher` | A client that requests the path `/` |
| `outpost` | Pod `drifter` | A client in another namespace that requests the path `/admin`, which the proxy denies |

`kubectl` already points at the playground cluster. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
