# Helpers for this lab's live checks. check.py runs this file in its own
# globals, so wants(), kubectl(), get() and command() are available here.
# Jaeger v2.22.0 answers trace queries on its API v3 (OTLP JSON).
import base64
import datetime
import json
import re

NS, MONITORING = 'starfleet-087-020-03-01', 'monitoring-087-020-03-01'
JAEGER = 'http://jaeger.' + MONITORING + '.svc.cluster.local:16686/api/v3'


def jaeger(path, params=None):
    """Call the Jaeger query API from the shuttle pod and return the JSON answer."""
    args = ['kubectl', '-n', NS, 'exec', 'shuttle', '--', 'curl', '-s', '-m', '10', '-G', JAEGER + path]
    for key, value in (params or {}).items():
        args += ['--data-urlencode', key + '=' + value]
    result = command(args, success=False)
    assert result.returncode == 0, 'The shuttle pod could not reach the Jaeger query API'
    try:
        return json.loads(result.stdout)
    except ValueError:
        raise AssertionError('Jaeger returned no JSON for ' + path)


def hex_id(value):
    """Trace and span IDs as lower-case hex, whether the API sent hex or base64."""
    value = value or ''
    if re.fullmatch(r'[0-9a-fA-F]+', value):
        return value.lower()
    try:
        return base64.b64decode(value).hex()
    except ValueError:
        return value


def spans(answer):
    """Flatten an API v3 answer into (service, span) pairs."""
    result = answer.get('result') or {}
    pairs = []
    for resource in result.get('resourceSpans') or []:
        attributes = (resource.get('resource') or {}).get('attributes') or []
        service = next((item['value'].get('stringValue', '') for item in attributes if item.get('key') == 'service.name'), '')
        for scope in resource.get('scopeSpans') or []:
            for span in scope.get('spans') or []:
                pairs.append((service, span))
    return pairs


def duration(span):
    return int(span.get('endTimeUnixNano', 0)) - int(span.get('startTimeUnixNano', 0))


def trace(trace_id):
    found = spans(jaeger('/traces/' + trace_id))
    assert found, 'Jaeger has no trace ' + trace_id
    return found


def services(found):
    return sorted({service for service, _ in found})


def longest_service(found):
    return max(found, key=lambda pair: duration(pair[1]))[0]


def find_traces(service, since, extra=None):
    """Traces of a service that started after `since` (RFC 3339), by trace ID."""
    until = (datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(minutes=5)).strftime('%Y-%m-%dT%H:%M:%SZ')
    params = {'query.serviceName': service, 'query.startTimeMin': since, 'query.startTimeMax': until, 'query.searchDepth': '20'}
    params.update(extra or {})
    traces = {}
    for service_name, span in spans(jaeger('/traces', params)):
        traces.setdefault(hex_id(span.get('traceId')), []).append((service_name, span))
    return traces


def report(name):
    """The keys of the learner's report ConfigMap."""
    return get('configmap', name, NS).get('data') or {}


def key(data, name):
    assert data.get(name), 'The report has no value for the key ' + name
    return data[name].strip()


def last_change(kind, name, namespace):
    """The newest managedFields time of an object: when it was last written."""
    # kubectl get hides managedFields unless --show-managed-fields is set.
    answer = json.loads(kubectl('-n', namespace, 'get', kind, name, '-o', 'json', '--show-managed-fields'))
    times = [item['time'] for item in answer['metadata'].get('managedFields') or [] if item.get('time')]
    assert times, 'The ' + kind + ' ' + name + ' in ' + namespace + ' shows no write time'
    return max(times)


def newest_ready_pod(namespace, app, since):
    """Every pod of an app is ready and was created at or after `since`; return the newest start."""
    pods = json.loads(kubectl('-n', namespace, 'get', 'pods', '-l', 'app=' + app, '-o', 'json'))['items']
    pods = [pod for pod in pods if not pod['metadata'].get('deletionTimestamp')]
    assert pods, 'No pod of ' + app + ' runs in ' + namespace
    for pod in pods:
        ready = any(item['type'] == 'Ready' and item['status'] == 'True' for item in pod['status'].get('conditions', []))
        assert ready, 'The pod ' + pod['metadata']['name'] + ' is not ready'
        assert pod['metadata']['creationTimestamp'] >= since, 'The pod ' + pod['metadata']['name'] + ' started before the last change of its configuration'
    return max(pod['metadata']['creationTimestamp'] for pod in pods)


def config_text(namespace, name, data_key):
    data = get('configmap', name, namespace).get('data') or {}
    assert data.get(data_key), 'The ConfigMap ' + name + ' has no key ' + data_key
    return [line for line in data[data_key].splitlines() if line.strip() and not line.strip().startswith('#')]


def indent(line):
    return len(line) - len(line.lstrip())


def child(lines, name):
    """In a YAML block, the value text after `name:` and the lines nested under it (None if absent)."""
    if not lines:
        return None, None
    level = min(indent(line) for line in lines)
    for number, line in enumerate(lines):
        if indent(line) == level and line.strip().split(':', 1)[0].strip().strip('"') == name and ':' in line:
            nested = []
            for following in lines[number + 1:]:
                if indent(following) <= level:
                    break
                nested.append(following)
            return line.split(':', 1)[1].strip(), nested
    return None, None



def jaeger_config():
    return config_text(MONITORING, 'jaeger-config', 'config.yaml')


def batch_settings():
    _, processors = child(jaeger_config(), 'processors')
    assert processors, 'jaeger-config has no processors block'
    _, batch = child(processors, 'batch')
    assert batch is not None, 'jaeger-config defines no processor batch'
    return {line.split(':', 1)[0].strip(): line.split(':', 1)[1].strip() for line in batch if ':' in line}


def traces_processors():
    _, service = child(jaeger_config(), 'service')
    _, pipelines = child(service, 'pipelines')
    _, traces = child(pipelines, 'traces')
    assert traces, 'jaeger-config has no traces pipeline'
    inline, nested = child(traces, 'processors')
    assert inline is not None, 'The traces pipeline has no processors list'
    names = [item.strip().strip('"') for item in inline.strip('[]').split(',') if item.strip()]
    names += [line.strip()[1:].strip().strip('"') for line in nested or [] if line.strip().startswith('-')]
    return names


if wants('batch-processor-defined'):
    settings = batch_settings()
    assert settings.get('send_batch_size') == '512', 'The processor batch does not set send_batch_size: 512'
    assert settings.get('timeout') == '5s', 'The processor batch does not set timeout: 5s'

if wants('batch-in-traces-pipeline'):
    assert 'batch' in traces_processors(), 'The traces pipeline does not list the processor batch'

if wants('jaeger-restarted-and-serving'):
    assert 'batch' in traces_processors(), 'The traces pipeline does not list the processor batch'
    newest_ready_pod(MONITORING, 'jaeger', last_change('configmap', 'jaeger-config', MONITORING))
    listed = jaeger('/services').get('services') or []
    assert 'edge' in listed, 'Jaeger does not list the service edge; it receives no spans'
