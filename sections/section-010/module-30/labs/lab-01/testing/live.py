# Live checks for this lab. check.py runs this file in its own globals, so
# wants(), kubectl(), get() and command() are available here.
import json

NS, MON = 'starfleet-087-010-03-01', 'monitoring-087-010-03-01'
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

if wants('conntrack-limit-metric-recorded'):
    recorded = report('saturation-report', 'conntrack-limit-metric')
    assert recorded == 'node_nf_conntrack_entries_limit', 'conntrack-limit-metric must name the node-exporter metric for the size of the conntrack table, found ' + recorded
if wants('retransmission-query-works'):
    saved = compact(report('saturation-report', 'retransmission-query'))
    assert 'node_netstat_Tcp_RetransSegs' in saved and 'node_netstat_Tcp_OutSegs' in saved, 'The query must use node_netstat_Tcp_RetransSegs and node_netstat_Tcp_OutSegs'
    assert saved.count('rate(') >= 2 and '[5m]' in saved, 'The query must take the rate of both counters over 5 minutes'
    assert saved.index('RetransSegs') < saved.index('/') < saved.index('OutSegs'), 'The query must divide the retransmitted segments by the sent segments'
    assert query(report('saturation-report', 'retransmission-query')), 'The saved query returns no series'
if wants('targets-up-recorded'):
    recorded = report('saturation-report', 'targets-up')
    live = query('count(up == 1)')
    assert live, 'Prometheus returned no targets yet'
    assert recorded == live[0]['value'][1], 'targets-up must be ' + live[0]['value'][1] + ', found ' + recorded
