# Auditing Traffic with Logs

Picture a request to an admin path that a proxy denied last night. Metrics show that the number of denied requests went up. They do not show which pod sent the request, which path it asked for or at what time. To answer those questions, you need a log: a record with one line for each event.

An audit is a check of who did what, when and with what result. In a Kubernetes cluster, the records for a network audit come from several places. The DNS server writes one line for each name lookup. A proxy writes one line for each HTTP request. The network plugin can record each network flow between pods, including the flows that a policy dropped. The Kubernetes API server records who changed a Service or a NetworkPolicy.

Logs are easy to lose and easy to misread. A container log lives on the node and disappears with the pod. A default log format can leave out the client address. In this section, you learn to turn on the right logs, read them field by field and write an audit result that someone else can check.

## What you will learn

The section moves from single log lines to a full audit:

- **Auditing DNS Traffic With CoreDNS Logs.** Turn on the `log` plugin of CoreDNS, the cluster DNS server, read each field of a query line, log only failed lookups and find the pod that sent a query.
- **Auditing HTTP Traffic With Envoy Access Logs.** Read the access log of an Envoy proxy, see why the default format cannot name the client, and switch to a JSON format that records the client address.
- **Collecting Logs From Nodes And Pods.** Find the log file of a container on the node, learn when the kubelet rotates and removes it, see how a node collector ships it away, and read the audit policy of the API server.
- **Analysing Logs And Correlating With Traces.** Count and group log lines with `awk` and `jq`, follow one request with its request ID and trace ID, and write an audit report with a time window and its limits.
- **Auditing Network Flows With Hubble.** Read the flow log of the Cilium network plugin with Hubble, filter flows by pod and verdict, and find the flows that a policy dropped, in the terminal and in the Hubble web interface.

## How this section works

Each module has its own playground: a private `kind` cluster that runs Kubernetes v1.37. Start it from the first page of the module and keep it running while you read, because the pages have commands to try.

When a page teaches a skill you can be graded on, a lab comes right after it. A lab gives you a short task in a fresh cluster and checks your result. Each module ends with a summary and a short knowledge check.

## By the end of this section

You will be able to:

- turn on query logging in CoreDNS and name the pod behind a failed lookup;
- write an Envoy access log format that records the client address, the method, the path and the response code;
- explain where container logs live, when they are lost and how a collector keeps a copy;
- count denied requests in a log and join a log line to other records with a request ID or a trace ID;
- find dropped network flows and their source pod with Hubble.
