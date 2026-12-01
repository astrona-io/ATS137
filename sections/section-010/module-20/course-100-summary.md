# Summary

A registry is a server that stores images in repositories and sends them to Docker Engine. Docker Hub, `docker.io`, is the default. A full image name has a registry, a namespace, a repository and a tag, as in `docker.io/library/nginx:1.30.8-alpine`. Docker fills in `docker.io`, `library` and `latest` when you leave them out, and treats the first part as a registry only when it has a dot, a colon or is `localhost`. `docker search` finds repositories on Docker Hub only and needs internet access.

A tag is a pointer that the owner can move to a new manifest at any time. A digest, `sha256:` plus the hash of a manifest, always names the same content. `docker pull image@sha256:...` fetches exactly that content, `docker image ls --digests` and the `RepoDigests` field show where an image came from, and a multi-platform image has one index digest for every platform.

To share an image, tag it with the registry in its name, such as `localhost:5000/beacon:1.0`, and run `docker push`. The registry reports the digest it stored; a single-platform push of a multi-platform image gets a new digest. The registry API lists repositories at `/v2/_catalog` and tags at `/v2/<name>/tags/list`, and a `HEAD` request for a manifest returns `Docker-Content-Digest`. A second tag pushed for the same image sends no layers again.

Key facts to remember:

- No registry in the name means Docker Hub.
- No tag means `latest`, which is only a name.
- Pin a digest to run exactly the tested image.
- `docker image rm` removes local names, never registry content.

<!-- astrona:playground:destroy -->
