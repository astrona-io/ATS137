#!/usr/bin/env bash
# Starting state of ats-137-lab-010-01-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload alpine:3.24.4 busybox:1.37.0 nginx:1.30.8-alpine redis:8.8.4-alpine
# Three tags in one repository; two of them point to the same image.
sudo docker tag alpine:3.24.4 tools-137-0101:1.0
sudo docker tag alpine:3.24.4 tools-137-0101:1.1
sudo docker tag busybox:1.37.0 tools-137-0101:2.0
