---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**Counting history rows.** The history has eight rows, but only four of them are layers. The check `layer-count` compares the number with `RootFS.Layers`.

**`REPORT_PORT=8137` in the file.** The check `env-value` wants only the value, `8137`, without the name and the equals sign.

**A truncated command.** Copying from the default `docker history` table gives text that ends in `…`. Use `--no-trunc`. The check `largest-step` accepts the text with or without the `# buildkit` suffix.

**Sorting the human-readable sizes.** `sort -n` reads `8.95MB` as 8.95 and `20MB` as 20 only by luck. With `kB` and `MB` in one list, the order is wrong. Sort the byte values from `--human=false`.

**The `ADD` step.** On some machines the Alpine base step looks big. Compare the sizes in bytes: the `RUN` step that wrote 20 MB is larger.
