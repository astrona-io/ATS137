# Filter And Format The List

On a busy machine, `docker image ls` prints dozens of rows. Scripts need even less: often one ID or one list of names, with no header and no padding. This part shows how to choose the rows with `--filter` and the fields with `-q`, `--no-trunc` and `--format`.

## Choose the rows with a repository or a filter

The simplest filter is a repository name after the command, as in `docker image ls probe`. `--filter` (short form `-f`) gives more control. The `reference` filter matches image names with wildcards: `*` matches any text inside one part of the name. Tag `alpine:3.24.4` as `probe:1.0` and `probe:latest` and `busybox:1.37.0` as `probe:2.0` again, then keep only the `1.x` tags:

```sh
docker image ls --filter 'reference=probe:1.*'
```

```text
IMAGE       ID             DISK USAGE   CONTENT SIZE   EXTRA
probe:1.0   f59abe656b69       13.2MB         4.28MB        
```

Two `reference` filters add up: a row is shown when it matches either one. Other filters are `dangling=true` for images without a name, `before=<image>` and `since=<image>` for images created before or after another one, and `label=<key>` for images with a label.

## Print only IDs or full IDs

Scripts often need only the IDs. `-q` (quiet) prints one short ID per row and nothing else:

```sh
docker image ls -q probe
```

```text
f59abe656b69
f59abe656b69
a7dbc319b143
```

The same ID appears twice, because two tags point to it. When you pass these IDs to another command, remember that each row is a name, not a separate image. When you need the full ID instead, add `--no-trunc`. Docker Engine 29 then uses the older column layout, with `REPOSITORY` and `TAG` in separate columns:

```sh
docker image ls --no-trunc probe
```

```text
REPOSITORY   TAG       IMAGE ID                                                                  CREATED       SIZE
probe        1.0       sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf   3 weeks ago   13.2MB
probe        latest    sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf   3 weeks ago   13.2MB
probe        2.0       sha256:a7dbc319b1438115a207e11930dc4bb3e643dcb3ec0bdd694bb36cd8fad289ec   2 years ago   6.09MB
```

`CREATED` is the time the image was built, not the time you pulled it. The `busybox` image was built two years ago, even though the machine pulled it today.

## Print chosen fields with --format

`--format` takes a Go template: text with field names in double curly braces, which Docker fills in for each row. The fields include `.Repository`, `.Tag`, `.ID`, `.Digest`, `.CreatedSince` and `.Size`. This template prints the name and the short ID of each tag, one per line, with no header:

```sh
docker image ls --format '{{.Repository}}:{{.Tag}} {{.ID}}' probe
```

```text
probe:1.0 f59abe656b69
probe:latest f59abe656b69
probe:2.0 a7dbc319b143
```

Output like this is easy to save to a file with `>`, or to filter with `grep` and `awk`. When you want a table with a header instead, start the template with `table`, and separate the columns with `\t`:

```sh
docker image ls --format 'table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}' probe
```

```text
REPOSITORY   TAG       IMAGE ID       SIZE
probe        1.0       f59abe656b69   13.2MB
probe        latest    f59abe656b69   13.2MB
probe        2.0       a7dbc319b143   6.09MB
```

`--format json` prints each row as one JSON object, which is the safest input for a program. Remove the example tags when you are done:

```sh
docker image rm probe:1.0 probe:latest probe:2.0
```

You can now list exactly the rows and the fields a task needs. The question still open is where these images came from, and how a name like `nginx:1.30.8-alpine` finds its way to the right server.

## Common pitfalls

> [!WARNING]
> - Quote templates and filters with single quotes. Without quotes, the shell may change `*` and `{{ }}` before Docker sees them.
> - `-q` prints one ID per tag, so the same ID can appear several times.
> - `reference=alpine*` matches `alpine` but not `nginx:1.30.8-alpine`: the pattern starts at the repository name. Use `reference=*:*alpine` to match a tag.
