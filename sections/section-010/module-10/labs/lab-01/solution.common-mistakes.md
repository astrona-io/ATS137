---
title: Common Mistakes
order: 2
summary: What the checks reject and how to fix it.
---

# Common Mistakes

**The short ID in `nginx-id-137-0101.txt`.** The check `nginx-id` wants the full ID that `docker image inspect --format '{{.Id}}'` prints, including `sha256:`. Twelve characters from the list are not enough.

**The table header in a file.** Redirecting plain `docker image ls` writes the header and the padded columns. Use `--format` so each line holds only `repository:tag`.

**Only the tag text.** `1.0` alone is not enough; each line needs the repository too, as in `tools-137-0101:1.0`.

**Leaving out `tools-137-0101:1.0` in `same-137-0101.txt`.** The task asks for every tag with that image, and the tag itself is one of them.

**Retagging to make the files match.** The checks read the current tags from Docker Engine. Adding or removing a tag changes the expected answer and breaks the task's constraint.
