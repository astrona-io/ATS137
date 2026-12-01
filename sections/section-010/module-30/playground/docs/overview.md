---
title: "Guided Practice: Image Layers"
---
# Guided Practice: Image Layers

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine with Docker Engine, logged in as `student`, who may run `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

Three images are pulled, and `~/layers/Dockerfile` holds the example Dockerfile. Check both:

```sh
docker image ls
cat ~/layers/Dockerfile
```

## Suggested exercises

1. Read the layers of `alpine:3.24.4` with `docker image inspect --format '{{json .RootFS}}'`.
2. Build `~/layers` as `relay:1.0`, count its layers and compare the count with the rows of `docker history relay:1.0`.
3. Change the Dockerfile so that one `RUN` creates and deletes the file, build it as `relay:2.0`, and compare the sizes in `docker image ls relay`.
4. Compare `docker history nginx:1.30.8-alpine` with `docker history --no-trunc --human=false --format '{{.Size}}\t{{.CreatedBy}}' nginx:1.30.8-alpine`.
5. Read `Config.Env`, `Config.Cmd` and `Config.WorkingDir` of `python:3.14.10-slim` with Go templates.
6. Remove `relay:1.0` and `relay:2.0` with `docker image rm`.
