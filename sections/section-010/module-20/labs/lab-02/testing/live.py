# Live checks for this lab. check.py runs this file in its own globals, so
# wants(), kubectl(), get() and command() are available here.
import json

NS, MON = 'starfleet-087-010-02-02', 'monitoring-087-010-02-02'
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

RECORD, GROUP = 'pod:network_receive_bytes:rate1m', 'network-baseline'

if wants('recording-rule-loaded'):
    rule_named(RECORD, 'record', GROUP)
    baseline_kept()
if wants('recorded-series-has-fetcher'):
    expression = compact(rule_named(RECORD, 'record', GROUP)['query'])
    assert 'container_network_receive_bytes_total' in expression and 'rate(' in expression and '[1m]' in expression, 'The rule must record the 1 minute rate of container_network_receive_bytes_total'
    assert 'namespace="' + NS + '"' in expression, 'The rule must keep only the namespace ' + NS
    assert 'by(pod)' in expression, 'The rule must sum the rate by pod'
    series = query(RECORD)
    pods = pods_of_namespace()
    assert series and all(item['metric'].get('pod') in pods for item in series), 'The recorded metric must hold one series per pod of ' + NS
    assert any(item['metric'].get('pod', '').startswith('fetcher-') for item in series), 'The recorded metric has no series for the fetcher pod yet'
if wants('busiest-pod-recorded'):
    recorded = report('network-baseline', 'busiest-receiver-pod')
    top = query('topk(1, ' + RECORD + ')')
    assert top, 'The recorded metric has no value yet'
    assert recorded == top[0]['metric'].get('pod'), 'busiest-receiver-pod must be ' + str(top[0]['metric'].get('pod')) + ', found ' + recorded
if wants('node-drop-query-works'):
    saved = report('network-baseline', 'node-drop-query')
    assert 'node_network_receive_drop_total' in saved and 'rate(' in compact(saved), 'node-drop-query must use rate() on node_network_receive_drop_total'
    series = query(saved)
    assert series and all('device' in item['metric'] for item in series), 'node-drop-query must return one series per network device'
