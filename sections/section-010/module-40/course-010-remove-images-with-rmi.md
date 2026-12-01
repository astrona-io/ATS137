# Remove Images With docker image rm

Removing an image sounds simple, but an image can have several names and can be in use by containers. Docker Engine protects you from deleting content that something still needs. This part shows what `docker image rm` removes in each case, and how to read the errors it prints.

## Removing a name

`docker image rm`, also written `docker rmi`, takes image names or IDs. When an image has more than one name, removing one name only untags it. Give `alpine:3.24.4` two extra names and remove one of them:

```sh
docker tag alpine:3.24.4 cargo:1.0
docker tag alpine:3.24.4 cargo:1.1
docker image rm cargo:1.0
```

```text
Untagged: cargo:1.0
```

`Untagged` means that only the name is gone. The image is still there under its other names:

```sh
docker image ls --filter reference=alpine --filter reference=cargo
```

```text
IMAGE           ID             DISK USAGE   CONTENT SIZE   EXTRA
alpine:3.24.4   f59abe656b69       13.2MB         4.28MB        
cargo:1.1       f59abe656b69       13.2MB         4.28MB        
```

Docker Engine deletes the image content only when the last name is removed and no container uses it. Then the output has `Deleted:` lines too, one for the image and one for each layer that no other image needs.

## Removing by ID

An ID names the image, not one of its names. When several names point to the image, Docker Engine refuses to guess which ones you meant:

```sh
docker image rm f59abe656b69
```

```text
Error response from daemon: conflict: unable to delete f59abe656b69 (must be forced) - image is referenced in multiple repositories
```

To delete it anyway, remove the names one by one, or add `-f` (force). With `-f`, Docker Engine removes every name and the image. Use a name when you mean a name, and an ID only when you really want the image gone with all its names. Remove the example name now:

```sh
docker image rm cargo:1.1
```

```text
Untagged: cargo:1.1
```

## Images that containers use

A container needs its image for as long as the container exists, even when it is stopped. Build a small image, start a container from it, then try to remove the image:

```dockerfile
FROM alpine:3.24.4
RUN echo orbit > /build.txt
```

Save the file as `Dockerfile` in an empty folder, then build it and start a container:

```sh
docker build -q -t cargo:1.0 .
docker run -d --name orbit cargo:1.0 sleep 3600
```

The build prints the new image ID, and `docker run -d` prints the container ID. Now try to remove the image:

```sh
docker image rm cargo:1.0
```

```text
Error response from daemon: conflict: unable to delete cargo:1.0 (must be forced) - container 056cea05b06f is using its referenced image 5f9af611d066
```

Docker Engine names the container that blocks the removal. The safe fix is to remove the container first. `-f` does not help the way it seems to: it removes the name, but the image stays, because the container still uses it.

```sh
docker image rm -f cargo:1.0
docker ps --filter name=orbit
```

```text
Untagged: cargo:1.0
CONTAINER ID   IMAGE          COMMAND        CREATED        STATUS                  PORTS     NAMES
056cea05b06f   5f9af611d066   "sleep 3600"   1 second ago   Up Less than a second             orbit
```

The container still runs, but its `IMAGE` column now shows a bare ID: the image has no name any more. An image without a name is a dangling image, and it is the topic of the next step of the cleanup. Remove the container with `docker rm -f orbit`.

![Diagram: what docker image rm does in each case](images/image-rm-cases.svg)

The drawing sums up the cases: a name is untagged, the last name deletes the image, and an image in use stays.

You can now remove names and images and read the conflicts. The forced removal left an image without a name, and those images need their own cleanup.

## Common pitfalls

> [!WARNING]
> - `docker image rm` with an ID fails when the image has several names. Remove the names, or force it on purpose.
> - `-f` on an image that a container uses removes only the name. The image stays and becomes dangling.
> - A stopped container still holds its image. Remove the container before the image.
