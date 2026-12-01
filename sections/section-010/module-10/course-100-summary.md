# Summary

Docker Engine keeps the images it has pulled or built in its image store on the machine. `docker image ls`, also written `docker image list` or `docker images`, lists them. It shows local images only; it never asks a registry.

Each row is one name, a repository and a tag such as `alpine:3.24.4`. The `ID` column identifies the image itself: it is the start of a SHA-256 hash of the content. `docker tag` adds a name to an existing image without copying it, so several rows can share one ID. `docker image inspect --format '{{.Id}}'` prints the full ID. `DISK USAGE` is the unpacked size on this disk, `CONTENT SIZE` the compressed size, and `EXTRA` shows `U` when a container uses the image.

`--filter` chooses the rows, for example `reference=probe:1.*` or `dangling=true`. `-q` prints only IDs, `--no-trunc` prints full IDs in the older column layout, and `--format` with a Go template prints only the fields you name, such as `{{.Repository}}:{{.Tag}} {{.ID}}`.

Key facts to remember:

- A tag points to one image; an image can have many tags.
- Same ID means same image, however many names it has.
- Sizes in the list repeat for every tag of an image.
- Quote filters and templates with single quotes.

<!-- astrona:playground:destroy -->
