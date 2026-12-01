# Live checks for this lab. check.py runs this file in its own globals, so
# wants(), kubectl(), get() and command() are available here.
import json

NS, MON = 'starfleet-087-010-01-01', 'monitoring-087-010-01-01'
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

RECEIVE = 'container_network_receive_bytes_total'

if wants('busiest-receiver-recorded'):
    recorded = report('network-report', 'busiest-receiver-pod')
    top = query('topk(1, sum by (pod) (rate(' + RECEIVE + '{namespace="' + NS + '"}[2m])))')
    assert top, 'Prometheus has no receive rate for the pods of ' + NS + ' yet; wait a minute and submit again'
    assert recorded == top[0]['metric'].get('pod'), 'busiest-receiver-pod must be ' + str(top[0]['metric'].get('pod')) + ', found ' + recorded
if wants('drop-metric-recorded'):
    recorded = report('network-report', 'receive-drop-metric')
    assert recorded == 'node_network_receive_drop_total', 'receive-drop-metric must name the node-exporter counter of received packets that were dropped, found ' + recorded
if wants('receive-query-works'):
    saved = report('network-report', 'pod-receive-query')
    assert RECEIVE in saved, 'pod-receive-query must use ' + RECEIVE
    assert 'rate(' in compact(saved), 'pod-receive-query must turn the counter into a rate with rate()'
    series = query(saved)
    assert series, 'pod-receive-query returns no series'
    pods = pods_of_namespace()
    for item in series:
        pod = item['metric'].get('pod')
        assert pod in pods, 'Every series of pod-receive-query must belong to one pod of ' + NS + ', found ' + json.dumps(item['metric'])
