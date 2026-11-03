---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Auditing Traffic with Logs

This section explains how to audit network traffic from logs. It covers the CoreDNS query log, how to select which answers are logged, how to name the pod behind a client address, the Envoy access log and how to switch it to a JSON format that holds the client address.

Each module has a landing page, two reading parts and a summary. The readings use a private playground for hands-on steps. Each module has one graded lab, and the section ends with a capstone lab and a knowledge check.

## Modules

**Auditing DNS Traffic With CoreDNS Logs**

- Read the Corefile and find the server block.
- Enable the `log` plugin and read each field of a log line.
- Restrict logging to some response classes.
- Explain how the `reload` plugin applies a changed Corefile.
- Identify the pod that sent a failing query.

**Auditing HTTP Traffic With Envoy Access Logs**

- Describe the access logger of an Envoy listener.
- Explain why the default format cannot identify the client.
- Write a `json_format` with the client address, method, path and response code.
- Find denied requests and their client in the log.

## Labs and quiz

The labs are marked UNTESTED: they passed static checks and have not been run. The capstone lab combines the skills of the section. The quiz has single-choice questions and a pass score of 70 percent.
