# Dangling Images And docker image prune

Some images lose their names without anyone deciding to delete them. They still take disk space, but they no longer show up under a name you would think of removing. These are dangling images. This part shows where they come from, how to find them, and how to remove them all in one step.

## What a dangling image is

A dangling image is an image with no name: no repository and no tag. `docker image ls` shows it as `<untagged>`. Dangling images appear in a few ways: a build without `-t`, a forced removal of a name while a container still uses the image, or a pull or build that moves a tag on an older storage driver. With the containerd image store, the default in Docker Engine 29, a build that moves a tag deletes the old image when nothing else uses it, so this last case is rare on new installs.

Build two images without `-t` to see it. Save this as `Dockerfile`:

```dockerfile
FROM alpine:3.24.4
RUN echo one > /build.txt
```

Build it, change `one` to `two` in the file, and build it again:

```sh
docker build -q .
```

```text
sha256:3846c312a49fa119897ef177e53126bec625406e1a251b7858e177661c8a66f0
```

The second build prints another ID, `sha256:a2df010d76db...`. Neither build gave its image a name.

## Find dangling images

The `dangling=true` filter lists only images without a name:

```sh
docker image ls --filter dangling=true
```

```text
IMAGE        ID             DISK USAGE   CONTENT SIZE   EXTRA
<untagged>   3846c312a49f       13.1MB         4.19MB        
<untagged>   a2df010d76db       13.1MB         4.19MB        
```

With `-q`, the same filter prints only the IDs, which is handy to count them or to pass them to another command. A dangling image that a container uses shows `U` in `EXTRA`; Docker Engine keeps it until the container is removed.

## Remove them with docker image prune

`docker image prune` removes every dangling image that no container uses. It asks before it deletes anything:

```text
WARNING! This will remove all dangling images.
Are you sure you want to continue? [y/N] 
```

`-f` (force) skips the question, which scripts need:

```sh
docker image prune -f
```

```text
Deleted Images:
untagged: sha256:3846c312a49fa119897ef177e53126bec625406e1a251b7858e177661c8a66f0
deleted: sha256:3846c312a49fa119897ef177e53126bec625406e1a251b7858e177661c8a66f0
deleted: sha256:9d608d0656e6615745ee731e7b419aaa4dda7439e0478dd0a698677446ff79ea
deleted: sha256:cdb28897a568a1c0d291f3bd7eabe64975ca73de291a134f50f8c21682e9e8c1
untagged: sha256:a2df010d76db1ba4e94b89f2d21eb49866935999b221e56825b6d48b0a685436
deleted: sha256:a2df010d76db1ba4e94b89f2d21eb49866935999b221e56825b6d48b0a685436
deleted: sha256:0be06c48197d40e2424c5637343178ef0bd5429c43f133f5a3654fc9da10f680
deleted: sha256:6307620fd4f7f37f85fcd0eef42d5b10bd99ad6f927aea31c495de3b0f80ffdc

Total reclaimed space: 16.52kB
```

Each image was deleted with its own small layer and its own content records. The Alpine base layer stayed, because `alpine:3.24.4` still uses it; that is why the reclaimed space is only 16.52 kB. The `dangling=true` filter now prints an empty list.

## prune -a removes much more

`docker image prune -a` (all) removes every image that no container uses, not only the dangling ones. That includes `alpine:3.24.4` and every other base image you pulled on purpose. The question says so:

```text
WARNING! This will remove all images without at least one container associated to them.
Are you sure you want to continue? [y/N] 
```

On a laptop, `-a` frees a lot of space, and the next `docker run` or build simply pulls the images again. On a machine without internet access, or before a demonstration, it can remove images that you cannot get back quickly. Both forms take `--filter`, for example `--filter until=24h` for images older than one day, or `--filter label=<key>=<value>`.

You can now find and remove dangling images safely, and you know when to reach for `-a`. The remaining question is how much space Docker uses in total, and where.

## Common pitfalls

> [!WARNING]
> - `docker image prune -a` removes every unused image, including base images you still want. Read the warning before you answer `y`.
> - A dangling image that a container uses is not pruned. Remove the container first.
> - The `DISK USAGE` of a dangling image counts shared layers too. Pruning it frees only the layers no other image uses.
