---
title: "Guided Practice: Registries, Tags And Digests"
---
# Guided Practice: Registries, Tags And Digests

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine with Docker Engine, logged in as `student`, who may run `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

A private registry runs in the container `registry` on `localhost:5000`, and four images are pulled. Check both:

```sh
docker ps --filter name=registry
curl -s http://127.0.0.1:5000/v2/_catalog
docker image ls
```

## Suggested exercises

1. Pull `docker.io/library/alpine:3.24.4` and `alpine:3.24.4` and compare the last line of each output.
2. Pull `alpine` by the digest from the `Digest:` line, then list the images with `--digests`.
3. Tag `busybox:1.37.0` as `localhost:5000/beacon:1.0`, push it and read the `digest:` line.
4. List the registry's repositories and tags with `curl`, and read the digest of the tag with a `HEAD` request.
5. Remove the local name, pull it back from the registry, and compare `RepoDigests` with the pushed digest.
6. Push a second tag `stable` for the same image and check that both tags have one digest.
7. If the playground can reach Docker Hub, try `docker search --limit 5 redis` and `--filter is-official=true`.
