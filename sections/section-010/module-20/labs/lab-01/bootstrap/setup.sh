#!/usr/bin/env bash
# Starting state of ats-137-lab-010-02-01. vm/install.sh runs this file inside the lab VM
# as the VM administrator user, from /opt/astrona-lab.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/helpers.sh"
prepare_vm
install_docker
preload registry:3.1.2 nginx:1.30.8-alpine
# The lab registry on localhost:5000 holds web-137-0201:1.0; the
# machine itself does not have that image name yet.
start_registry
sudo docker tag nginx:1.30.8-alpine localhost:5000/web-137-0201:1.0
retry sudo docker push -q localhost:5000/web-137-0201:1.0 >/dev/null
sudo docker image rm localhost:5000/web-137-0201:1.0 >/dev/null
