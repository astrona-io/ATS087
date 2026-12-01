# Live checks for this lab. check.py runs this file in its own globals, so
# wants(), kubectl(), get() and command() are available here.
NS = 'starfleet-087-030-04-01'
REQUEST_ID = 'audit-ats087-0001'


def report(key):
    data = get('configmap', 'audit-record', NS).get('data') or {}
    value = (data.get(key) or '').strip()
    assert value, 'The ConfigMap audit-record has no value for ' + key
    return value


def request_line():
    lines = [line for line in kubectl('-n', NS, 'logs', 'deployment/edge').splitlines() if f'"{REQUEST_ID}"' in line]
    assert lines, 'The edge log has no line with the request ID ' + REQUEST_ID
    fields = lines[-1].split('"')
    assert len(fields) > 2 and len(fields[1].split()) >= 2 and fields[2].split(), 'The edge log line of the request is not in the default format'
    return fields


if wants('request-line-in-log'):
    assert report('request-id') == REQUEST_ID, 'request-id must be the ID you sent, ' + REQUEST_ID
    request_line()
if wants('response-code-matches-log'):
    value = report('response-code')
    expected = request_line()[2].split()[0]
    assert value == expected, 'response-code must be the code the edge log shows for the request, ' + expected
if wants('request-path-matches-log'):
    value = report('request-path')
    expected = request_line()[1].split()[1]
    assert value == expected, 'request-path must be the path the edge log shows for the request, ' + expected
