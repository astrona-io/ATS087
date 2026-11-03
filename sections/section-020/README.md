---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Troubleshooting End to End Network Performance with Tracing

This section explains how to find where a request loses time. It covers spans and the trace context header, how proxies export spans to a tracing backend, how to read the nesting of a trace, how to search for slow traces and how sampling decides which requests are recorded.

Each module has a landing page, two reading parts and a summary. The readings use a private playground for hands-on steps. Each module has one graded lab, and the section ends with a capstone lab and a knowledge check.

## Modules

**Spans And Trace Context**

- Define a span and a trace and name the fields of a span.
- Read the four fields of a `traceparent` header.
- Explain how a proxy joins or starts a trace.
- Describe the path from Envoy through OTLP to Jaeger.
- Query Jaeger for the spans of one trace ID.

**Finding Slow Hops And Sampling Traces**

- Compute the own time of a span.
- Search a tracing backend for traces slower than a given duration.
- Read the request path from the tags of a span.
- Explain head-based sampling and change the sampling rate of an Envoy proxy.

## Labs and quiz

The labs are marked UNTESTED: they passed static checks and have not been run. The tracing labs use `jq` on your machine. The capstone lab combines the skills of the section. The quiz has single-choice questions and a pass score of 70 percent.
