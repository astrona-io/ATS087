# Troubleshooting End to End Network Performance with Tracing

Picture a request that takes three seconds instead of thirty milliseconds. It passed through two proxies and a web server, and each of them says it did its job. Metrics tell you that requests are slow, but not which hop made them slow.

Distributed tracing answers that question. Each hop records a span, which is the start time and duration of its work, and every span of one request shares a trace ID. A tracing backend such as Jaeger collects the spans and shows them as one trace, so you can see where the time went.

Tracing is easy to switch on and easy to get wrong. A proxy that samples too little records nothing useful. An application that does not forward one header splits a trace in two. In this section, you learn how traces are built, carried and stored, and how to find the slow or broken hop.

## What you will learn

The section moves from a single trace to the whole tracing pipeline:

- **Spans And Trace Context.** What a span and a trace are, how the `traceparent` header carries the trace from one hop to the next, and how Envoy proxies send their spans to Jaeger.
- **Finding Slow Hops And Sampling Traces.** How to compute the time each hop added, search for slow traces, and set how many requests a proxy records.
- **OpenTelemetry Collector Pipelines.** How a collector receives, processes and exports spans, which processors a pipeline needs and in which order, and where head and tail sampling decide.
- **Context Propagation Through Applications And Proxies.** Which headers carry the context, what an application must copy, how older formats clash with the standard, and how to find the hop where a trace breaks.

## How this section works

Each module has its own playground: a private `kind` cluster that runs Kubernetes v1.35, with Envoy proxies, a small web server and Jaeger already in place. Start it from the first page of the module and keep it running while you read, because every page has commands to try. The Jaeger web interface opens in a browser tab of the playground.

When a page teaches a skill you can be graded on, a lab comes right after it. A lab gives you a short task in a fresh cluster and checks your result. Each module ends with a summary and a short knowledge check.

## By the end of this section

You will be able to:

- read the four fields of a `traceparent` header and explain how a proxy joins or starts a trace;
- query Jaeger for one trace by its ID and for traces slower than a given duration;
- compute the own time of a span and name the hop that made a request slow;
- change the sampling rate of an Envoy proxy and explain what a rate of zero hides;
- read a collector configuration and put the memory limiter and batch processors in the right order;
- find the hop where a trace breaks and say whether the cause is a missing header, a format clash or the sampled flag.
