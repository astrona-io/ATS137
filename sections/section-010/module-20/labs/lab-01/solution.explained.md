---
title: Why Each Step Works
order: 1
summary: How the registry name, the digest and the second tag fit together.
---

# Why Each Step Works

**The registry in the name.** Docker Engine reads the first part of `localhost:5000/web-137-0201:1.0` as the registry, because it is `localhost` with a port. Without that part, Docker Engine would ask Docker Hub for a repository named `web-137-0201`.

**Which digest counts.** The registry stores a manifest for each tag, and the digest is the hash of that manifest. `docker pull` prints it on the `Digest:` line, and Docker Engine keeps it in `RepoDigests`. Both are the value the registry reports in its `Docker-Content-Digest` header.

**A tag is pushed, not copied.** A registry has no command to copy a tag. You add the tag on the machine with `docker tag` and push it. The registry already has every layer and the manifest, so it only records the new tag, and both tags name the same digest.
