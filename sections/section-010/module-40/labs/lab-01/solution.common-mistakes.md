---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**Removing by ID.** `docker image rm f59abe656b69` points at the Alpine image, not at the tag. It fails because the image has several names, and with `-f` it removes `alpine:3.24.4` too. The check `tags-removed` then fails.

**`docker image prune -a`.** It removes every image without a container, including `alpine:3.24.4` and `busybox:1.37.0`. Use the plain form for dangling images.

**Forcing the nginx image.** `docker image rm -f nginx:1.30.8-alpine` untags the image while the container runs. The image becomes dangling and `nginx:1.30.8-alpine` is gone, so the checks `dangling-pruned` and `in-use-kept` fail.

**Counting too early.** A count saved before the cleanup includes the dangling images. The check `image-count` compares the file with the current `docker system df` total.

**The whole table in the file.** The file must hold only the number. Use `--format` with `{{if eq .Type "Images"}}` and `grep .`.
