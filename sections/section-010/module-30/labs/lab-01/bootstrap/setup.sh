#!/usr/bin/env bash
# Starting state of ats-137-lab-010-03-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload alpine:3.24.4
# Build the image the learner takes apart. The Dockerfile stays
# outside the learner's home: the answers come from Docker.
sudo install -d -m 0700 /opt/report-137-0301
sudo tee /opt/report-137-0301/Dockerfile >/dev/null <<'EOF'
FROM alpine:3.24.4
LABEL org.opencontainers.image.title="report-137-0301"
ENV REPORT_PORT=8137
RUN head -c 20000000 /dev/urandom > /opt/cache.bin
RUN rm /opt/cache.bin
COPY report.sh /usr/local/bin/report.sh
CMD ["/usr/local/bin/report.sh"]
EOF
printf '#!/bin/sh\necho "report on port $REPORT_PORT"\n' | sudo tee /opt/report-137-0301/report.sh >/dev/null
sudo chmod 0755 /opt/report-137-0301/report.sh
retry sudo docker build -q -t report-137-0301:1.0 /opt/report-137-0301 >/dev/null
sudo rm -rf /opt/report-137-0301
