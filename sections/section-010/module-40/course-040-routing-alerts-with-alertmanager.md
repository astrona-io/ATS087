# Routing Alerts With Alertmanager

Prometheus evaluates rules and sends firing alerts to Alertmanager. Alertmanager is a separate server that decides who is told, when and how often. It does four things with each alert: it groups it, routes it, and checks whether a silence or an inhibition mutes it.

![Diagram: a firing alert travels from Prometheus to Alertmanager, which groups it, checks silences and inhibition, and routes it by labels to the on-call or team-chat receiver](images/alert-path.svg)

The drawing shows that the labels of the alert decide every step after Prometheus, which is why the rule sets them with care.

The first step joins alerts that belong together.

## Grouping

Alertmanager groups alerts that share the labels named in `group_by`, so that 50 alerts from one outage send one message. `group_wait` is the time to wait for more alerts before the first message, `group_interval` is the time between messages about new alerts in a group, and `repeat_interval` is the time before an unchanged alert is sent again. Each group then needs a destination.

## Routing

The routing tree has a root route and child routes. Each child route has `matchers`, such as `severity="page"`, and a `receiver`. The first matching child route sends the alert, unless it has `continue: true`. A receiver defines the target, for example an email address or a webhook.

The configuration file of Alertmanager, usually named `alertmanager.yml`, holds the tree. The playground does not run Alertmanager, so read this example instead of applying it:

```yaml
route:
  receiver: team-chat
  group_by: [alertname, namespace]
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 4h
  routes:
  - matchers:
    - severity="page"
    receiver: on-call
receivers:
- name: team-chat
- name: on-call
```

An alert with the label `severity="page"` matches the child route and goes to `on-call`. Every other alert stays on the root route and goes to `team-chat`. The receivers here have only a name; a real one also lists where the message goes.

Not every alert that matches a route should reach a person, and two more features decide that.

## Silences and inhibition

A silence mutes alerts that match given matchers for a time, for example during planned work. An inhibition rule mutes an alert when another alert is firing. For example, an alert about a failing service can be inhibited while the alert for its whole node is firing. Both are set in Alertmanager, not in the rule file of Prometheus. A silence is created at run time, through the web page or the API of Alertmanager. An inhibition rule is part of the configuration file:

```yaml
inhibit_rules:
- source_matchers:
  - alertname="NodeDown"
  target_matchers:
  - severity="warning"
  equal: [instance]
```

While an alert named `NodeDown` fires, this rule mutes every alert with `severity="warning"` that has the same `instance` label. The `equal` list keeps the rule to the same node, so a failure on one node does not mute the warnings of another.

All of this happens only if Prometheus knows where Alertmanager is.

## How Prometheus finds Alertmanager

The `alerting` section of the Prometheus configuration lists the Alertmanager addresses. Without it, Prometheus still evaluates the rules, and the alert states appear in its own API, but nobody is told.

## Checking the Alertmanager address in the playground

The playground has no Alertmanager, so check what Prometheus is configured to send to:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://prometheus.monitoring.svc.cluster.local:9090/api/v1/alertmanagers
```

The lists `activeAlertmanagers` and `droppedAlertmanagers` are empty here, which shows that no Alertmanager is configured. Alert states are still visible at the `/api/v1/alerts` path.

You now know the whole path of an alert: an expression, a `for` time, labels, a route and a receiver.

## Common pitfalls

> [!WARNING]
> Routing depends on labels, so a typo in the `severity` label sends an alert to the default receiver. The first matching route wins, so put the specific routes before the general ones. A silence hides the alert but the rule still fires.
