# Live checks for this lab. check.py runs this file in its own globals, so
# wants(), kubectl(), get() and command() are available here.
import json

NS, MON = 'starfleet-087-010-04-01', 'monitoring-087-010-04-01'
PROMETHEUS = 'http://prometheus.' + MON + '.svc.cluster.local:9090'


def prometheus(path, **parameters):
    """Call the Prometheus HTTP API from the shuttle pod and return the parsed answer."""
    args = ['kubectl', '-n', NS, 'exec', 'shuttle', '--', 'curl', '-s', '-m', '10', '-G', PROMETHEUS + path]
    for key, value in parameters.items():
        args += ['--data-urlencode', key + '=' + value]
    result = command(args, success=False)
    assert result.returncode == 0 and result.stdout.strip(), 'Prometheus did not answer the shuttle pod'
    return json.loads(result.stdout)


def query(expression):
    answer = prometheus('/api/v1/query', query=expression)
    assert answer.get('status') == 'success', 'Prometheus rejected the query: ' + expression
    return answer['data']['result']


def report(name, key):
    data = get('configmap', name, NS).get('data') or {}
    value = (data.get(key) or '').strip()
    assert value, 'The ConfigMap ' + name + ' in ' + NS + ' has no value for the key ' + key
    return value


def pods_of_namespace():
    return {item['metadata']['name'] for item in json.loads(kubectl('-n', NS, 'get', 'pods', '-o', 'json'))['items']}


def compact(expression):
    """The expression without spaces, so the checks do not depend on formatting."""
    return expression.replace(' ', '')


def rule_named(name, kind, group_name):
    """The loaded rule with this name; it must sit in the given group."""
    groups = prometheus('/api/v1/rules', type=kind)['data']['groups']
    for group in groups:
        for rule in group['rules']:
            if rule.get('name') == name:
                assert group['name'] == group_name, 'The rule ' + name + ' must be in the group ' + group_name + ', not ' + group['name']
                assert rule.get('health') == 'ok', 'Prometheus reports the rule ' + name + ' as unhealthy: ' + str(rule.get('lastError'))
                return rule
    raise AssertionError('Prometheus has not loaded the rule ' + name + '; change the ConfigMap prometheus-rules in ' + MON + ' and reload Prometheus')


def baseline_kept():
    groups = [group['name'] for group in prometheus('/api/v1/rules')['data']['groups']]
    assert 'starfleet-baseline' in groups, 'Keep the rule group starfleet-baseline'

ALERT, GROUP = 'DnsSlowAnswers', 'dns-latency'

if wants('alert-rule-loaded'):
    rule_named(ALERT, 'alert', GROUP)
    baseline_kept()
if wants('alert-uses-quantile-of-dns-duration'):
    expression = compact(rule_named(ALERT, 'alert', GROUP)['query'])
    assert expression.startswith('histogram_quantile(0.95,'), 'The expression must start with histogram_quantile(0.95, ...)'
    assert 'coredns_dns_request_duration_seconds_bucket' in expression and '[5m]' in expression, 'The quantile must use the rate of coredns_dns_request_duration_seconds_bucket over 5 minutes'
    assert 'le' in expression, 'Keep the le label when you sum the buckets'
    assert expression.endswith('>0.5'), 'The expression must compare the quantile with > 0.5'
if wants('alert-has-severity-and-duration'):
    rule = rule_named(ALERT, 'alert', GROUP)
    assert rule.get('duration') == 120, 'The alert must wait 2 minutes (for: 2m)'
    assert (rule.get('labels') or {}).get('severity') == 'page', 'The alert must have the label severity: page'
