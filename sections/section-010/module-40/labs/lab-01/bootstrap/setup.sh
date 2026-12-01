#!/usr/bin/env bash
# Starting state of ats-137-lab-010-04-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload alpine:3.24.4 busybox:1.37.0 nginx:1.30.8-alpine
# Two extra tags, two dangling (untagged) images and a running container.
sudo docker tag alpine:3.24.4 old-137-0401:1.0
sudo docker tag busybox:1.37.0 old-137-0401:2.0
sudo install -d -m 0700 /opt/old-137-0401
for n in 1 2; do
  printf 'FROM alpine:3.24.4\nRUN echo build-%s > /build.txt\n' "$n" | sudo tee /opt/old-137-0401/Dockerfile >/dev/null
  retry sudo docker build -q /opt/old-137-0401 >/dev/null
done
sudo rm -rf /opt/old-137-0401
sudo docker run -d --name keep-137-0401 nginx:1.30.8-alpine >/dev/null
