# Clean Up Images Without Breaking A Container — Solution

You solve this lab with `docker image rm`, `docker image prune` and `docker system df`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

List the extra tags, the dangling images and the container:

```sh
docker image ls old-137-0401
docker image ls --filter dangling=true
docker ps --filter name=keep-137-0401 --format '{{.Names}} {{.Image}} {{.Status}}'
```

```text
IMAGE              ID             DISK USAGE   CONTENT SIZE   EXTRA
old-137-0401:1.0   f59abe656b69       13.2MB         4.28MB        
old-137-0401:2.0   a7dbc319b143       6.09MB          1.9MB        
IMAGE        ID             DISK USAGE   CONTENT SIZE   EXTRA
<untagged>   9a17c289a326       13.1MB         4.19MB        
<untagged>   d333db21b180       13.1MB         4.19MB        
keep-137-0401 nginx:1.30.8-alpine Up Less than a second
```

The IDs and times differ on your machine. `old-137-0401:1.0` has the same ID as `alpine:3.24.4`, and `old-137-0401:2.0` the same as `busybox:1.37.0`: they are extra names, not extra images.

## Step 2: remove the tags (check `tags-removed`)

Remove the two names:

```sh
docker image rm old-137-0401:1.0 old-137-0401:2.0
```

```text
Untagged: old-137-0401:1.0
Untagged: old-137-0401:2.0
```

`Untagged` without `Deleted` shows that the images stay for `alpine:3.24.4` and `busybox:1.37.0`. Do not remove by ID: an ID would point at the Alpine or BusyBox image itself.

## Step 3: prune the dangling images (check `dangling-pruned`)

```sh
docker image prune -f
```

```text
Deleted Images:
untagged: sha256:d333db21b1803c80b11deae9d25c4c8e6396e7e2020df88a89cd016a861c2656
deleted: sha256:d333db21b1803c80b11deae9d25c4c8e6396e7e2020df88a89cd016a861c2656
deleted: sha256:af7521bbdaa7df016e44145fcc7df80f352cbeb052d317a210bb1aa0621d4da3
deleted: sha256:29f4e12a719b831f0ec6e7d821619ac302f151de4e847af8b6f99c0be75830f3
untagged: sha256:9a17c289a326dc0a0e143661994b6fa2ddb47c1793a9db2ccaea8a35575ec478
deleted: sha256:9a17c289a326dc0a0e143661994b6fa2ddb47c1793a9db2ccaea8a35575ec478
deleted: sha256:0e530c1940cb324e688a9d528b43bfdff298ea4e0e85d9fa37f7d578db0a7d7f
deleted: sha256:b03a590e4a9196397a02c391d4f41ae3ba3b44eb36151d0bc0d7b952abb7ea31

Total reclaimed space: 16.53kB
```

Check that the list is empty now:

```sh
docker image ls --filter dangling=true
```

```text
IMAGE   ID             DISK USAGE   CONTENT SIZE   EXTRA
```

## Step 4: confirm the container (check `in-use-kept`)

The cleanup did not touch the running container or its image:

```sh
docker ps --filter name=keep-137-0401 --format '{{.Names}} {{.Image}} {{.Status}}'
```

```text
keep-137-0401 nginx:1.30.8-alpine Up 2 minutes
```

Do not use `docker image prune -a` here: it would remove `alpine:3.24.4` and `busybox:1.37.0`, because no container uses them.

## Step 5: save the image count (check `image-count`)

Read the disk usage first:

```sh
docker system df
```

The `Images` row shows `TOTAL` 3 in the lab: `alpine:3.24.4`, `busybox:1.37.0` and `nginx:1.30.8-alpine`. `ACTIVE` is 1, because only `nginx` has a container. The sizes depend on the machine. Save the total with a template:

```sh
docker system df --format '{{if eq .Type "Images"}}{{.TotalCount}}{{end}}' | grep . > images-137-0401.txt
cat images-137-0401.txt
```

```text
3
```

## Step 6: submit

Watch `astrona submit --watch` until every check is green, then stop it with Ctrl+C and grade for real:

```sh
astrona submit --watch
astrona submit
```

`astrona submit` records the result and ends the attempt.
