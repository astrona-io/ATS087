# Welcome To The Course

Welcome, and thank you for joining. This course is about one question: when the network of a Kubernetes cluster is slow or fails, how do you find out where and why? You will collect metrics, follow traces and read logs on real clusters on your own machine. At the end, you will know which tool shows which problem, and which component wrote the data you are looking at.

This page tells you who the course is for, what you will be able to do, and how the course works. Read it once before you start. It takes about five minutes.

## Who this course is for

This course is for people who already run Kubernetes and now want to understand its network in depth. You should be able to create a pod, a Deployment and a Service with `kubectl`, and read a YAML file without help. You do not need to know Prometheus, OpenTelemetry or Envoy. The course explains every term the first time it appears.

Many readers prepare for the Certified Kubernetes Network Engineer (CKNE) exam. The CKNE is a hands-on exam from the Cloud Native Computing Foundation (CNCF) and the Linux Foundation. It lasts two hours, and you solve tasks on live clusters with a terminal and with web-based tools. This course covers the Observability domain of that exam, which is worth 15% of the score. If you do not plan to take the exam, the course still teaches skills you can use at work every day.

## What you will be able to do

The course follows the official Observability objectives. When you finish, you will be able to:

- Read the network metrics of nodes, pods, CoreDNS and kube-proxy in Prometheus, and turn them into rates, ratios and alerts.
- Follow one request through several services with OpenTelemetry and Jaeger, and find the hop that adds the delay.
- Audit traffic with logs: CoreDNS query logs, Envoy access logs and the flow logs that Hubble records for Cilium.

Each of these is a section of the course, and the sections come in this order.

## Words you will see

A few words come back on almost every page. The course uses the real terms, because these are the words you meet in the documentation, in the tools and in the exam.

- **Metric:** a number that a program exposes and a monitoring system collects at fixed intervals, for example the bytes a network interface has received.
- **Prometheus:** the monitoring system that collects (scrapes) metrics from targets over HTTP and stores them as time series.
- **PromQL:** the query language of Prometheus.
- **Trace:** the record of one request on its way through several services. Each step of the trace is a span.
- **OpenTelemetry:** the open standard and the set of tools that create, carry and export traces, metrics and logs.
- **Jaeger:** the tracing system that stores traces and shows them in a web user interface.
- **Access log:** one log line per request that a proxy such as Envoy writes, with fields such as the status code and the duration.
- **Flow log:** one record per network connection or packet decision, such as the flows that Hubble records for Cilium.

Each module defines the other terms it needs when they first appear.

## The example application

Every example and lab uses the same small application, so you can focus on the observability tool and not on a new app each time. The workloads have short names: `bridge`, `scout`, `shuttle` and `probe`. Most of them run in a namespace called `starfleet`, and a second namespace called `outpost` plays the role of another team. Prometheus and Jaeger run in a namespace called `monitoring`.

The names have no technical meaning. They are just easy to tell apart in a command, a graph or a log line. In a lab, the namespace names get a number at the end, for example `starfleet-087-010-01-01`, so that each lab has its own namespaces and labs never get in each other's way.

## How the course is laid out

The course has one section for each objective. Each section starts with a short introduction to what you will learn in it. A section then has several modules, and each module covers one topic.

A module has four kinds of pages. The landing page lists the goals, what you should know first and the order of the parts. The parts do the real teaching, one idea per part. A graded lab comes right after the part it practises. The summary page closes the module and repeats the key ideas.

Every module comes with a playground. A playground is a private, ungraded practice environment that runs on your machine as a kind cluster. kind (Kubernetes in Docker) is a tool that runs each Kubernetes node as a container. Labs run in their own separate environment, so you can try things in the playground without any risk to your lab score. When a module uses a web tool, such as the Prometheus, Jaeger or Hubble user interface, the playground and the lab open it as a browser tab next to the terminal.

## How to read a page

Each part reads like a short chapter of a book. It opens with the problem it solves, explains how the system works, and then shows it on the playground. You run each command yourself and compare your output with the output on the page. Allow about 15 minutes per part, including the hands-on steps.

Each part ends with a "Common pitfalls" box. It lists the mistakes people make most often with that topic. Read it carefully, because many exam tasks test exactly these details.

When you reach a lab, try to solve the task on your own first. The task tells you what the result must look like, and the platform checks your cluster when you submit. Open the solution only when you are done or truly stuck. You learn the most when you find the answer yourself.

Ready? The next page shows you how to set up your machine for the course.
