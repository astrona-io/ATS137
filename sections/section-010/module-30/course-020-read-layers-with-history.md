# Read Layers With docker history

An image you pulled comes without its Dockerfile. When an image is bigger than expected, or you want to know how it was made, you need another way to see its build steps. `docker history` lists them, newest first, with the size each step added. This part reads that list.

## The history of a base image

Start with a small image. `docker history` prints one row per build step:

```sh
docker history alpine:3.24.4
```

```text
IMAGE          CREATED       CREATED BY                                      SIZE      COMMENT
f59abe656b69   3 weeks ago   CMD ["/bin/sh"]                                 0B        buildkit.dockerfile.v0
<missing>      3 weeks ago   ADD alpine-minirootfs-3.24.4-aarch64.tar.gz …   8.95MB    buildkit.dockerfile.v0
```

The newest step is at the top. `CREATED BY` is the instruction of the step, and `SIZE` is what that step added to the file system. `CMD` added 0 bytes, because it only changed the configuration. `ADD` unpacked the Alpine base files, 8.95 MB. The output comes from an `arm64` machine; on an `amd64` machine the file name says `x86_64`. `COMMENT` names the builder, here BuildKit, the default builder of Docker Engine.

The `IMAGE` column shows an ID only for the top row, the image itself. The older rows show `<missing>`: they were steps of a build on another machine, and they have no image of their own here. `<missing>` is normal and does not mean that anything is broken.

## The history of your own image

The history of `relay:1.0` shows the steps of its Dockerfile on top of the Alpine steps:

```sh
docker history relay:1.0
```

```text
IMAGE          CREATED                  CREATED BY                                      SIZE      COMMENT
9d951e63c8f0   Less than a second ago   CMD ["sh" "-c" "echo $GREETING"]                0B        buildkit.dockerfile.v0
<missing>      Less than a second ago   RUN /bin/sh -c rm /opt/blob.bin # buildkit      0B        buildkit.dockerfile.v0
<missing>      Less than a second ago   RUN /bin/sh -c head -c 5000000 /dev/urandom …   5MB       buildkit.dockerfile.v0
<missing>      Less than a second ago   ENV GREETING=hello                              0B        buildkit.dockerfile.v0
<missing>      3 weeks ago              CMD ["/bin/sh"]                                 0B        buildkit.dockerfile.v0
<missing>      3 weeks ago              ADD alpine-minirootfs-3.24.4-aarch64.tar.gz …   8.95MB    buildkit.dockerfile.v0
```

Each `RUN` shows the shell form that BuildKit ran, `/bin/sh -c` and the command. The step that created the file added 5 MB; the step that deleted it added 0 bytes, which confirms that the deletion did not free the space.

The history has six rows, but the image has three layers. Rows with `0B` from `ENV` and `CMD` are configuration steps with no layer. The `rm` step is a real layer even though its size rounds to 0 bytes: it holds only the mark that the file is deleted.

## Full commands and exact sizes

The table cuts long commands with `…`. `--no-trunc` prints them in full, and `--format` picks the fields you need. This template prints the size and the full command of each row, separated by a tab:

```sh
docker history --no-trunc --format '{{.Size}}\t{{.CreatedBy}}' relay:1.0
```

```text
0B	CMD ["sh" "-c" "echo $GREETING"]
0B	RUN /bin/sh -c rm /opt/blob.bin # buildkit
5MB	RUN /bin/sh -c head -c 5000000 /dev/urandom > /opt/blob.bin # buildkit
0B	ENV GREETING=hello
0B	CMD ["/bin/sh"]
8.95MB	ADD alpine-minirootfs-3.24.4-aarch64.tar.gz / # buildkit
```

`--human=false` prints sizes in bytes instead of `5MB`, which makes rows easy to sort with `sort -n`. The other format fields are `.ID`, `.CreatedSince`, `.CreatedAt` and `.Comment`, and `-q` prints only the `IMAGE` column.

You can now see each build step and what it cost. The history shows how an image was made, but not the settings that a container gets when it starts. Those live in the image configuration.

## Common pitfalls

> [!WARNING]
> - `<missing>` in the `IMAGE` column is normal for pulled images and for build steps. It is not an error.
> - The number of history rows is not the number of layers. Count the layers in `RootFS.Layers` instead.
> - Sizes like `5MB` are rounded. Use `--human=false` when you compare or sort sizes.
