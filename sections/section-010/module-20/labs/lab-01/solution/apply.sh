#!/usr/bin/env bash
# Reference solution. It runs the learner's commands as the student user
# (as_student), so files and containers look as if the learner made them.
set -euo pipefail
[[ "$(cat /etc/astrona-lab-name 2>/dev/null)" == "ats-137-lab-010-02-01" ]] || { echo 'Refusing to run outside the lab VM ats-137-lab-010-02-01' >&2; exit 1; }
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/bootstrap/helpers.sh"
as_student bash -s <<'EOF'
docker pull localhost:5000/web-137-0201:1.0
docker image inspect --format '{{index .RepoDigests 0}}' localhost:5000/web-137-0201:1.0 | cut -d@ -f2 > web-digest-137-0201.txt
docker tag localhost:5000/web-137-0201:1.0 localhost:5000/web-137-0201:stable
docker push localhost:5000/web-137-0201:stable
EOF
