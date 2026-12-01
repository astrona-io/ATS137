# What docker image ls Shows

You cannot run, remove or share an image until you know its name. Docker Engine keeps every image it has pulled or built in its image store on the machine, and the `docker image ls` command lists them. This part runs the command and explains each column of its output.

## The local image list

The Docker CLI sends the request to Docker Engine, and Docker Engine answers with the images in its store. On the playground, the list holds the images that were pulled when the machine started:

```sh
docker image ls
```

```text
IMAGE                 ID             DISK USAGE   CONTENT SIZE   EXTRA
alpine:3.24.4         f59abe656b69       13.2MB         4.28MB        
busybox:1.37.0        a7dbc319b143       6.09MB          1.9MB        
hello-world:latest    1e4c05b897a7       18.5kB         10.3kB        
nginx:1.30.8-alpine   8eb04fe3b385        100MB         29.6MB        
python:3.14.10-slim   f57c4c23b985        203MB           46MB        
```

Each row is one image name. The list is sorted by name, and it shows only images on this machine. It does not ask Docker Hub or any other registry what exists there.

## The columns

Docker Engine 29 prints five columns by default. Each one answers one question about the image:

- `IMAGE` is the name: a repository and a tag, separated by a colon. `alpine` is the repository, a set of related images. `3.24.4` is the tag, a label that points to one image in that repository.
- `ID` is the short form of the image ID. The image ID is a SHA-256 hash that Docker computes from the image content. Docker shows the first 12 hexadecimal characters.
- `DISK USAGE` is the space the image takes on this disk, with its layers unpacked so containers can use them.
- `CONTENT SIZE` is the size of the compressed content, about what a pull downloads.
- `EXTRA` shows `U` when a container uses the image. An empty field means no container uses it.

The `ID` value is the part that identifies the image itself. Two rows with the same ID are the same image, even when their names differ.

## Other names for the same command

The `docker` command groups its subcommands by object: `docker image ...` for images and `docker container ...` for containers. `docker image ls` has two aliases that do exactly the same thing, `docker image list` and the older short form `docker images`:

```sh
docker images --filter reference=alpine
```

```text
IMAGE           ID             DISK USAGE   CONTENT SIZE   EXTRA
alpine:3.24.4   f59abe656b69       13.2MB         4.28MB        
```

You will meet all three forms in scripts and guides. This course writes `docker image ls`, because the object name makes the command easy to read.

## When the list is empty or short

The list shows only what Docker Engine has stored. When you ask for a repository that is not on the machine, Docker prints only the header and no error:

```sh
docker image ls hello
```

```text
IMAGE   ID             DISK USAGE   CONTENT SIZE   EXTRA
```

The repository name must match exactly: `hello` does not match `hello-world`. An empty list means "not on this machine", not "does not exist". To get an image that is not on the machine, you pull it from a registry.

You can now read the default list and say what each column means. The list hides one detail, though: one image can appear under several names, and the two size columns can differ a lot.

## Common pitfalls

> [!WARNING]
> - `docker image ls` lists local images only. It never shows what a registry offers.
> - A repository argument must match the whole repository name: `docker image ls hello` does not find `hello-world`.
> - Older guides show the columns `REPOSITORY TAG IMAGE ID CREATED SIZE`. Docker Engine 29 shows `IMAGE ID DISK USAGE CONTENT SIZE EXTRA` by default and switches back to the older columns only with options such as `--no-trunc` and `--digests`.
