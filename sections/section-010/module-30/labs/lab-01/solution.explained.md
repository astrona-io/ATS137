---
title: Why Each Step Works
order: 1
summary: Why the layer count, the variable and the largest step come from different places.
---

# Why Each Step Works

**Layers from `RootFS`, not from history.** `docker history` lists every build step, including `LABEL`, `ENV` and `CMD`, which change only the configuration. `RootFS.Layers` lists the real file system layers, so its length is the layer count.

**`Env` in the configuration.** `ENV` in a Dockerfile writes the variable into `Config.Env` of the image. Every container started from the image gets it, so the image itself is the place to read it.

**Bytes, not rounded sizes.** The table rounds sizes to values like `20MB` and `8.95MB`. `--human=false` prints bytes, which `sort -n` orders correctly. `--no-trunc` keeps the full command, because the table cuts long commands with `…`.

**The deleted file still counts.** The `rm` step adds a layer that only marks the file as deleted. The bytes stay in the layer of the `head` step, which is why that step is the largest.
