---
title: "Guided Practice: List Local Images"
---
# Guided Practice: List Local Images

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine with Docker Engine, logged in as `student`, who may run `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

Five images are already pulled. Check them:

```sh
docker image ls
```

## Suggested exercises

1. Run `docker image ls`, `docker image list` and `docker images` and compare the output.
2. Tag `alpine:3.24.4` as `probe:1.0` and `probe:latest`, and `busybox:1.37.0` as `probe:2.0`. List the repository `probe` and find the tags that share an ID.
3. Print the full ID of `probe:1.0` with `docker image inspect --format '{{.Id}}'`, and compare it with the `--no-trunc` list.
4. Print only `repository:tag` and the ID with `--format`, then save the output to a file.
5. Filter the list with `--filter 'reference=*:*alpine'` and with `--filter 'reference=probe:1.*'`.
6. Remove the `probe` tags with `docker image rm` and check that `alpine:3.24.4` is still there.
