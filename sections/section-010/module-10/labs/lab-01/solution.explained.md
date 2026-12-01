---
title: Why Each Step Works
order: 1
summary: Where each value comes from, and why the ID decides which tags belong together.
---

# Why Each Step Works

**`docker image inspect` for the full ID.** `docker image ls` cuts the ID to 12 characters to keep the table narrow. `docker image inspect` returns the full JSON of the image, and the template `{{.Id}}` picks the `Id` field, which holds the full ID with its `sha256:` prefix.

**A template instead of the table.** The default table pads columns with spaces and has a header. A template such as `{{.Repository}}:{{.Tag}}` prints exactly one name per line, which is the form the files need.

**Comparing IDs, not names.** A tag is only a name. Two tags point to the same image when they show the same image ID. The repository and the tag text say nothing about that: `1.1` could point to a newer image or to the same one.
