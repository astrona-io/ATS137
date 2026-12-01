#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-137-lab-010-01-01" ]] || { echo 'Refusing to run outside the lab VM ats-137-lab-010-01-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
as_student bash -s <<'EOF'
docker image inspect --format '{{.Id}}' nginx:1.30.8-alpine > nginx-id-137-0101.txt
docker image ls tools-137-0101 --format '{{.Repository}}:{{.Tag}}' > tools-137-0101.txt
id=$(docker image ls tools-137-0101:1.0 --format '{{.ID}}')
docker image ls tools-137-0101 --format '{{.ID}} {{.Repository}}:{{.Tag}}' | awk -v id="$id" '$1 == id {print $2}' > same-137-0101.txt
EOF
