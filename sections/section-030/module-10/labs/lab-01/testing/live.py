# Live checks for this lab. check.py runs this file in its own globals, so
# wants(), kubectl(), get() and command() are available here.
import re

NS = 'starfleet-087-030-01-01'


def corefile():
    return get('configmap', 'coredns', 'kube-system').get('data', {}).get('Corefile', '')


def log_enabled():
    assert re.search(r'^\s*log(\s|$)', corefile(), re.M), 'The Corefile in the ConfigMap coredns has no log plugin line'


def report(key):
    data = get('configmap', 'dns-audit', NS).get('data') or {}
    value = (data.get(key) or '').strip()
    assert value, 'The ConfigMap dns-audit has no value for ' + key
    return value


def fetcher_ip():
    address = kubectl('-n', NS, 'get', 'pods', '-l', 'app=fetcher', '--field-selector=status.phase=Running',
                      '-o', 'jsonpath={.items[0].status.podIP}')
    assert address, 'The fetcher pod has no IP address'
    return address


def nxdomain_lines(client):
    logs = kubectl('-n', 'kube-system', 'logs', '-l', 'k8s-app=kube-dns', '--tail=2000', '--prefix=false')
    return [line for line in logs.splitlines() if 'NXDOMAIN' in line and f'] {client}:' in line]


if wants('log-plugin-enabled'):
    log_enabled()
if wants('nxdomain-name-recorded'):
    log_enabled()
    name = report('nxdomain-name')
    assert name.endswith('.') and ' ' not in name, 'Write the name as the log prints it, with the trailing dot: ' + name
    assert any(f' IN {name} ' in line for line in nxdomain_lines(fetcher_ip())), \
        'No CoreDNS log line shows NXDOMAIN for ' + name + ' to the fetcher pod'
if wants('client-ip-recorded'):
    log_enabled()
    expected = fetcher_ip()
    assert report('client-ip') == expected, 'client-ip must be the pod IP address of fetcher, ' + expected
    assert nxdomain_lines(expected), 'The CoreDNS logs show no NXDOMAIN answer to ' + expected + ' yet'
