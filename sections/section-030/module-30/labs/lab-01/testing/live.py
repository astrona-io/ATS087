# Live checks for this lab. check.py runs this file in its own globals, so
# wants(), kubectl(), get() and command() are available here.
import json

NS = 'starfleet-087-030-03-01'


def report(key):
    data = get('configmap', 'log-report', NS).get('data') or {}
    value = (data.get(key) or '').strip()
    assert value, 'The ConfigMap log-report has no value for ' + key
    return value


def edge_pod():
    pods = json.loads(kubectl('-n', NS, 'get', 'pods', '-l', 'app=edge', '-o', 'json'))['items']
    running = [pod for pod in pods if pod['status'].get('phase') == 'Running' and not pod['metadata'].get('deletionTimestamp')]
    assert len(running) == 1, 'Exactly one edge pod must be running'
    return running[0]['metadata']


if wants('log-directory-recorded'):
    value = report('log-directory').rstrip('/')
    pod = edge_pod()
    expected = f"/var/log/pods/{NS}_{pod['name']}_{pod['uid']}"
    assert value == expected, 'log-directory must be the directory of the running edge pod on the node, ' + expected
if wants('edge-pod-uid-recorded'):
    value = report('edge-pod-uid')
    assert value == edge_pod()['uid'], 'edge-pod-uid must be the UID of the running edge pod'
if wants('denied-count-recorded'):
    value = report('denied-count')
    assert value.isdigit(), 'denied-count must be a plain number, not ' + value
    logs = kubectl('-n', NS, 'logs', 'pod/' + edge_pod()['name'], '-c', 'envoy')
    live = sum(1 for line in logs.splitlines() if '" 403 ' in line)
    assert 1 <= int(value) <= live, f'denied-count must be at least 1 and at most the {live} lines with 403 in the edge log'
