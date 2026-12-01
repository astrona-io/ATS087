# Live checks for this lab. check.py runs this file in its own globals, so
# wants(), kubectl(), get() and command() are available here.
import json
import re

NS, OUTPOST = 'starfleet-087-030-cap', 'outpost-087-030-cap'


def denial_logging():
    corefile = get('configmap', 'coredns', 'kube-system').get('data', {}).get('Corefile', '')
    assert re.search(r'^\s*log(\s|$)', corefile, re.M), 'The Corefile in the ConfigMap coredns has no log plugin line'
    assert len(re.findall(r'^\s*log(\s|$)', corefile, re.M)) == 1, 'The Corefile must have one log plugin line'
    assert re.search(r'^\s*log\b[^\n{]*\{\s*\n\s*class\s+denial\s*\n\s*\}', corefile, re.M), \
        'The log plugin must have a block with the single line class denial'


def pod_ip(namespace, label):
    address = kubectl('-n', namespace, 'get', 'pods', '-l', 'app=' + label, '--field-selector=status.phase=Running',
                      '-o', 'jsonpath={.items[0].status.podIP}')
    assert address, f'The {label} pod has no IP address'
    return address


def json_access_log():
    config = get('configmap', 'edge-envoy', NS).get('data', {}).get('envoy.yaml', '')
    assert 'json_format' in config, 'The access log in the ConfigMap edge-envoy has no json_format'


def json_entries():
    entries = []
    for line in kubectl('-n', NS, 'logs', 'deployment/edge', '--tail=1000').splitlines():
        if line.startswith('{'):
            try:
                entries.append(json.loads(line))
            except ValueError:
                continue
    return [entry for entry in entries if isinstance(entry, dict)]


def report(key):
    data = get('configmap', 'audit-report', NS).get('data') or {}
    value = (data.get(key) or '').strip()
    assert value, 'The ConfigMap audit-report has no value for ' + key
    return value


if wants('dns-logs-denials-only'):
    denial_logging()
if wants('dns-denial-logged'):
    denial_logging()
    client = pod_ip(NS, 'fetcher')
    logs = kubectl('-n', 'kube-system', 'logs', '-l', 'k8s-app=kube-dns', '--tail=2000', '--prefix=false')
    assert any('NXDOMAIN' in line and f'] {client}:' in line for line in logs.splitlines()), \
        'The CoreDNS logs show no NXDOMAIN answer to the fetcher pod ' + client
if wants('json-log-has-client'):
    json_access_log()
    client = pod_ip(OUTPOST, 'drifter')
    entries = json_entries()
    assert entries, 'The edge log has no JSON lines yet; restart the Deployment edge after the change'
    assert any(client in [str(value) for value in entry.values()] and '403' in [str(value) for value in entry.values()] for entry in entries), \
        'No JSON line of the edge log holds the client address ' + client + ' and the status 403'
if wants('audit-report-clients'):
    dns_client, http_client = pod_ip(NS, 'fetcher'), pod_ip(OUTPOST, 'drifter')
    assert report('dns-client-ip') == dns_client, 'dns-client-ip must be the pod IP of the client that gets NXDOMAIN answers, ' + dns_client
    assert report('http-denied-client-ip') == http_client, 'http-denied-client-ip must be the pod IP of the client that edge denies, ' + http_client
if wants('audit-report-path'):
    assert report('http-denied-path') == '/admin', 'http-denied-path must be the path that edge denies'
