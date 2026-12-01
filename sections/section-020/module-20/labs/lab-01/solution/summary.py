#!/usr/bin/env python3
"""Read a Jaeger API v3 answer on standard input and print facts about one trace.

When the answer holds several traces, it picks the trace with the longest
span. It exits with status 1 until the trace has spans from at least two
services, so a caller can retry while the spans are still on their way.
"""
import base64
import json
import re
import sys


def hex_id(value):
    value = value or ''
    if re.fullmatch(r'[0-9a-fA-F]+', value):
        return value.lower()
    try:
        return base64.b64decode(value).hex()
    except ValueError:
        return value


def duration(pair):
    span = pair[1]
    return int(span.get('endTimeUnixNano', 0)) - int(span.get('startTimeUnixNano', 0))


def main():
    try:
        result = json.load(sys.stdin).get('result') or {}
    except ValueError:
        sys.exit(1)
    traces = {}
    for resource in result.get('resourceSpans') or []:
        attributes = (resource.get('resource') or {}).get('attributes') or []
        service = next((item['value'].get('stringValue', '') for item in attributes if item.get('key') == 'service.name'), '')
        for scope in resource.get('scopeSpans') or []:
            for span in scope.get('spans') or []:
                traces.setdefault(hex_id(span.get('traceId')), []).append((service, span))
    if not traces:
        sys.exit(1)
    trace_id, pairs = max(traces.items(), key=lambda item: max(duration(pair) for pair in item[1]))
    names = sorted({service for service, _ in pairs})
    if len(names) < 2:
        sys.exit(1)
    print('trace-id=' + trace_id)
    print('services=' + ','.join(names))
    print('span-count=' + str(len(pairs)))
    print('longest-service=' + max(pairs, key=duration)[0])


if __name__ == '__main__':
    main()
