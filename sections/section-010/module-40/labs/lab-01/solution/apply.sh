#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-137-lab-010-04-01" ]] || { echo 'Refusing to run outside the lab VM ats-137-lab-010-04-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
as_student bash -s <<'EOF'
docker image rm old-137-0401:1.0 old-137-0401:2.0
docker image prune -f
docker system df --format '{{if eq .Type "Images"}}{{.TotalCount}}{{end}}' | grep . > images-137-0401.txt
EOF
