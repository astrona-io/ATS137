---
title: "Guided Practice: Remove Images And Reclaim Space"
---
# Guided Practice: Remove Images And Reclaim Space

Work in the playground terminal. It is a shell inside an Ubuntu 24.04 virtual machine with Docker Engine, logged in as `student`, who may run `docker` without `sudo`. Nothing here is graded, and you can break and retry as often as you like.

## Starting state

Four images are pulled, the repository `scratch-pad` has two tags, two dangling images exist, and the container `web` runs from `nginx:1.30.8-alpine`. Check it:

```sh
docker image ls
docker ps
docker system df
```

## Suggested exercises

1. Find the ID of `scratch-pad:1.0`, try `docker image rm` with that ID, and read why it fails. Then remove `scratch-pad:1.0` by name and read the output.
2. Try `docker image rm nginx:1.30.8-alpine` and read the conflict. Do not force it.
3. List the dangling images with `--filter dangling=true`, count them with `-q`, and remove them with `docker image prune -f`.
4. Compare `docker system df` before and after the prune, then read `docker system df -v`.
5. Stop `web` with `docker stop web`, run `docker system prune` and answer `N`. Read which kinds of data it would remove. Start `web` again with `docker start web`.
6. Print only the image count with `docker system df --format '{{if eq .Type "Images"}}{{.TotalCount}}{{end}}' | grep .`.
