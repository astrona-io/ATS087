# Live checks for this lab. check.py runs this file in its own globals, so
# wants(), kubectl(), get() and command() are available here. Hubble output
# depends on time and on the node, so the graders never read it: they compare
# the learner's record with the known starting state and read the metrics the
# Cilium agents export.
import json

NS = 'starfleet-087-030-05-01'


def audit():
    data = get('configmap', 'flow-audit', NS).get('data') or {}
    return {key: str(value).strip() for key, value in data.items()}


def agent_pods():
    pods = json.loads(kubectl('-n', 'kube-system', 'get', 'pods', '-l', 'k8s-app=cilium', '-o', 'json'))['items']
    names = [item['metadata']['name'] for item in pods if item['status'].get('phase') == 'Running']
    assert len(names) >= 2, 'A Cilium agent must run on both nodes'
    return names


def agent_metrics(pod):
    result = command(['kubectl', 'get', '--raw', f'/api/v1/namespaces/kube-system/pods/{pod}:9965/proxy/metrics'], success=False)
    assert result.returncode == 0, f'The Cilium agent {pod} does not serve Hubble metrics on port 9965'
    return result.stdout.splitlines()


if wants('dropped-source'):
    record = audit()
    assert record.get('source-pod') == 'outpost-087-030-05-01/scanner', 'source-pod must name the pod whose flows to vault are dropped, as namespace/pod'
if wants('drop-details'):
    record = audit()
    assert record.get('destination-port') == '9797', 'destination-port must be the destination port of the dropped flows'
    reason = record.get('drop-reason', '').lower().replace('_', ' ')
    assert reason == 'policy denied', 'drop-reason must be the drop reason Hubble shows for those flows'
if wants('drop-metrics'):
    get('service', 'hubble-metrics', 'kube-system')
    enabled = (get('configmap', 'cilium-config', 'kube-system').get('data') or {}).get('hubble-metrics', '').split()
    for name in ('drop', 'flow'):
        assert any(item == name or item.startswith(name + ':') for item in enabled), f'Enable the Hubble metric {name}'
    lines = []
    for pod in agent_pods():
        lines += agent_metrics(pod)
    assert any(line.startswith('hubble_flows_processed_total{') for line in lines), 'No agent exports hubble_flows_processed_total yet; restart the agents after the upgrade'
    assert any(line.startswith('hubble_drop_total{') and 'reason="POLICY_DENIED"' in line for line in lines), 'No agent exports hubble_drop_total with reason POLICY_DENIED yet'
