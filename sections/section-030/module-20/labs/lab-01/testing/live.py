# Live checks for this lab. check.py runs this file in its own globals, so
# wants(), kubectl(), get() and command() are available here.
import json

NS, OUTPOST = 'starfleet-087-030-02-01', 'outpost-087-030-02-01'


def json_access_log():
    config = get('configmap', 'edge-envoy', NS).get('data', {}).get('envoy.yaml', '')
    assert 'json_format' in config, 'The access log in the ConfigMap edge-envoy has no json_format'


def drifter_ip():
    address = get('pod', 'drifter', OUTPOST)['status'].get('podIP')
    assert address, 'The drifter pod has no IP address'
    return address


def json_entries():
    entries = []
    for line in kubectl('-n', NS, 'logs', 'deployment/edge', '--tail=1000').splitlines():
        if line.startswith('{'):
            try:
                entries.append(json.loads(line))
            except ValueError:
                continue
    return entries


def report(key):
    data = get('configmap', 'access-audit', NS).get('data') or {}
    value = (data.get(key) or '').strip()
    assert value, 'The ConfigMap access-audit has no value for ' + key
    return value


if wants('json-log-has-client'):
    json_access_log()
    client = drifter_ip()
    entries = json_entries()
    assert entries, 'The edge log has no JSON lines yet; restart the Deployment edge after the change'
    denied = [entry for entry in entries if isinstance(entry, dict)
              and client in [str(value) for value in entry.values()]
              and '403' in [str(value) for value in entry.values()]]
    assert denied, 'No JSON line of the edge log holds the client address ' + client + ' and the status 403'
if wants('client-ip-recorded'):
    expected = drifter_ip()
    assert report('denied-client-ip') == expected, 'denied-client-ip must be the address of the denied client, ' + expected
if wants('path-and-status-recorded'):
    assert report('denied-path') == '/admin', 'denied-path must be the path that edge denies'
    assert report('denied-status') == '403', 'denied-status must be the response code of the denied requests'
