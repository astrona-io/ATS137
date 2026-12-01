# Read Image IDs And Tags — Solution

You solve this lab with `docker image ls`, its `--format` option and `docker image inspect`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

List the repository of the task:

```sh
docker image ls tools-137-0101
```

```text
IMAGE                ID             DISK USAGE   CONTENT SIZE   EXTRA
tools-137-0101:1.0   f59abe656b69       13.2MB         4.28MB
tools-137-0101:1.1   f59abe656b69       13.2MB         4.28MB
tools-137-0101:2.0   a7dbc319b143       6.09MB          1.9MB
```

Two tags share the ID `f59abe656b69`. The IDs on your machine are the same, because they come from the image content.

## Step 2: save the full ID of nginx (check `nginx-id`)

The list shows only 12 characters. `docker image inspect` prints the full ID:

```sh
docker image inspect --format '{{.Id}}' nginx:1.30.8-alpine > nginx-id-137-0101.txt
cat nginx-id-137-0101.txt
```

```text
sha256:8eb04fe3b385090e9aa02961f77398ad09b6bf33ab07f6669a5bb7acce22c0d3
```

The file holds `sha256:` and 64 hexadecimal characters.

## Step 3: save every tag of the repository (check `tools-tags`)

A Go template prints each row as `repository:tag`:

```sh
docker image ls tools-137-0101 --format '{{.Repository}}:{{.Tag}}' > tools-137-0101.txt
cat tools-137-0101.txt
```

```text
tools-137-0101:1.0
tools-137-0101:1.1
tools-137-0101:2.0
```

## Step 4: save the tags that share one image (check `shared-id`)

Print the ID next to each name, then keep the rows with the ID of `tools-137-0101:1.0`:

```sh
docker image ls tools-137-0101 --format '{{.ID}} {{.Repository}}:{{.Tag}}'
```

```text
f59abe656b69 tools-137-0101:1.0
f59abe656b69 tools-137-0101:1.1
a7dbc319b143 tools-137-0101:2.0
```

`1.0` and `1.1` share the ID. Save those two names:

```sh
id=$(docker image ls tools-137-0101:1.0 --format '{{.ID}}')
docker image ls tools-137-0101 --format '{{.ID}} {{.Repository}}:{{.Tag}}' | awk -v id="$id" '$1 == id {print $2}' > same-137-0101.txt
cat same-137-0101.txt
```

```text
tools-137-0101:1.0
tools-137-0101:1.1
```

Typing the two lines by hand into the file works just as well.

## Step 5: submit

Watch `astrona submit --watch` until every check is green, then stop it with Ctrl+C and grade for real:

```sh
astrona submit --watch
astrona submit
```

`astrona submit` records the result and ends the attempt.
