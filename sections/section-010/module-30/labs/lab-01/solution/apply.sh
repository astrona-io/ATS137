#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-137-lab-010-03-01" ]] || { echo 'Refusing to run outside the lab VM ats-137-lab-010-03-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
as_student bash -s <<'EOF'
docker image inspect --format '{{len .RootFS.Layers}}' report-137-0301:1.0 > layers-137-0301.txt
docker image inspect --format '{{range .Config.Env}}{{println .}}{{end}}' report-137-0301:1.0 | sed -n 's/^REPORT_PORT=//p' > port-137-0301.txt
docker history --no-trunc --human=false --format '{{.Size}}{{"\t"}}{{.CreatedBy}}' report-137-0301:1.0 | sort -n -r | head -1 | cut -f2 > largest-137-0301.txt
EOF
