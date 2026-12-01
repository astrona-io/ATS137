---
title: Why Each Step Works
order: 1
summary: Why names, dangling images and the running container need different commands.
---

# Why Each Step Works

**Remove names, not images.** The two `old-137-0401` tags are extra names for `alpine:3.24.4` and `busybox:1.37.0`. `docker image rm` with a name removes only that name while other names remain, so the base images stay.

**Prune only dangling images.** `docker image prune` removes images without a name that no container uses. Those are exactly the two leftover builds. `-f` skips the question so the command does not wait for input.

**The container protects its image.** `nginx:1.30.8-alpine` is used by `keep-137-0401`, so neither prune form removes it. `docker image prune -a` would still remove the two base images, which the task keeps.

**Count after the cleanup.** `docker system df` counts every local image. Read it after steps 2 and 3, because the count changes with every removal. The check compares your number with what `docker system df` reports when you submit.
