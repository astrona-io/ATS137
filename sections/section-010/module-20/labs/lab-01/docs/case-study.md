---
title: Starting Environment
---
# Starting Environment

The lab is one Ubuntu 24.04 virtual machine with Docker Engine 29. You are logged in as `student`, who may run `docker` without `sudo`. A private registry, the image `registry:3.1.2`, runs in the container `registry` and answers on `localhost:5000` over plain HTTP. It holds the repository `web-137-0201` with the tag `1.0`. The image `nginx:1.30.8-alpine` is pulled, and `curl` is installed.
