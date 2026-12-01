---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**`docker pull web-137-0201:1.0`.** Without `localhost:5000/`, Docker Engine asks Docker Hub and fails. The check `pulled` wants the image under its full registry name.

**The image ID or the digest of `nginx`.** The registry's digest of `web-137-0201:1.0` is not the digest of `nginx:1.30.8-alpine` on Docker Hub: the push stored a single-platform manifest with its own digest. Take the value from `docker pull`, `RepoDigests` or the registry.

**`repository@digest` in the file.** `RepoDigests` prints `localhost:5000/web-137-0201@sha256:...`. The check `digest-recorded` wants only the part from `sha256:` on.

**Tagging `stable` without a push.** `docker tag` changes only the machine. The check `stable-pushed` asks the registry, so the tag must be pushed.

**Tagging another image as `stable`.** Tagging `nginx:1.30.8-alpine` directly and pushing it gives the tag another digest on some machines. Tag the image you pulled from the registry.
