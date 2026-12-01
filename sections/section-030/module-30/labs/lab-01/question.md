# Find And Count The Denied Requests In The Proxy Log

The Envoy proxy `edge` in namespace `starfleet-087-030-03-01` answers requests to `/admin` with the status 403. The security team wants to know where the log files of that pod live on the node, and how many denied requests the log shows.

1. Create the ConfigMap `log-report` in `starfleet-087-030-03-01` with the key `log-directory`: the full path of the directory on the node that holds the log files of the running `edge` pod.
2. Add the key `edge-pod-uid` to `log-report`: the UID of the running `edge` pod.
3. Add the key `denied-count` to `log-report`: the number of lines in the `edge` log with the response code 403, as a plain number.

Do not change, restart or delete any workload.
