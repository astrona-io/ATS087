# Get Your Machine Ready

Use Astrona, kubectl, kind, Podman, curl, jq and a shell for the practical exercises. The tracing and logging exercises filter JSON with jq on your own machine. Keep enough memory available for a private single-node cluster. The runtime downloads pinned container images for Prometheus, node-exporter, Jaeger, Envoy, podinfo and nginx.

Launch the module playground from the reading interface. A graded task launches its own environment and does not share state with the playground. Export only the kubeconfig returned for that environment, then check its context before running commands. The task and solution provide the exact private context name. Keep your personal cluster connection separate.

Work through the reading, attempt each task, then inspect the solution. The guided practice before the summary uses the ungraded playground. Cleanup markers end playground sessions, and the solution of each lab gives the destroy command for its independent environment.

The fixtures need no cloud account. Static checks verify content and scripts and do not establish a completed cluster run. The labs are marked untested.
