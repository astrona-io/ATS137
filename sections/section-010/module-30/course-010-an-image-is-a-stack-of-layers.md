# An Image Is A Stack Of Layers

Many images on one machine start from the same base, such as `alpine`. If every image kept its own full copy of the base files, the disk would fill fast and every pull would download the same files again. Docker avoids this with layers. This part shows what a layer is and which build steps create one.

## What a layer is

A layer is a read-only set of file system changes: files added, files changed and files deleted. An image is an ordered stack of layers plus a configuration, a JSON document with settings such as the environment variables and the command to run. When Docker Engine starts a container, it stacks the layers in order and adds one thin writable layer on top for the container.

The smallest images have one layer. `docker image inspect` lists the layers of an image in the field `RootFS`:

```sh
docker image inspect --format '{{json .RootFS}}' alpine:3.24.4
```

```text
{"Type":"layers","Layers":["sha256:3d971ddbca237031066ab6609a11ae2e9e5b109da24d5c5d94d2e584dd94bd54"]}
```

Each entry is the digest of the uncompressed layer content. `alpine:3.24.4` has exactly one layer: the files of the Alpine Linux base system.

## Build an image with more layers

A Dockerfile turns into layers step by step. The instructions `RUN`, `COPY` and `ADD` change files, so each one creates a layer. Instructions such as `ENV`, `LABEL` and `CMD` only change the configuration and create no layer. Save this as `Dockerfile` in a folder `layers`:

```dockerfile
FROM alpine:3.24.4
ENV GREETING=hello
RUN head -c 5000000 /dev/urandom > /opt/blob.bin
RUN rm /opt/blob.bin
CMD ["sh", "-c", "echo $GREETING"]
```

The first `RUN` writes a 5 MB file of random bytes, and the second deletes it again. Build it from inside the folder; `-q` prints only the new image ID:

```sh
cd ~/layers
docker build -q -t relay:1.0 .
```

```text
sha256:9d951e63c8f0801687356dddf0e269602df52efb15ba7170a1fa54bd966f5454
```

Then check the result. Count the layers and run the image:

```sh
docker image inspect --format '{{len .RootFS.Layers}}' relay:1.0
docker run --rm relay:1.0
```

```text
3
hello
```

The image has three layers: the Alpine base layer, one for the first `RUN` and one for the second `RUN`. `ENV` and `CMD` added no layer. The image ID on your machine differs, because the random bytes differ in every build.

![Diagram: the layers of relay:1.0 and the container layer on top](images/layer-stack.svg)

The drawing shows the stack from the bottom: the base layer, the two `RUN` layers, the configuration beside them, and the writable layer that each container adds.

## Shared layers

Layers are stored once per machine. `relay:1.0` uses the same base layer as `alpine:3.24.4`, the digest `sha256:3d971ddb...`, so Docker Engine did not copy it. A registry works the same way: a push or a pull skips every layer that the other side already has.

The second `RUN` deleted the file, but a layer can never change a lower layer. The deletion is a new layer that marks the file as removed, and the 5 MB of random bytes stay in the layer below. You can see that in the size:

```sh
docker image ls relay
```

```text
IMAGE       ID             DISK USAGE   CONTENT SIZE   EXTRA
relay:1.0   9d951e63c8f0       23.1MB          9.2MB        
```

The content size, 9.2 MB, is the 4.28 MB of `alpine:3.24.4` plus the 5 MB file, which compresses badly because it is random. Deleting a file in a later step hides it, but the image still carries it.

You now know that an image is a stack of layers and a configuration, and that each file-changing step adds a layer. The open question is which step added which layer and how big each one is.

## Common pitfalls

> [!WARNING]
> - Deleting a file in a later `RUN` does not shrink the image. Create and delete temporary files in the same `RUN` step.
> - `ENV`, `LABEL`, `CMD` and `EXPOSE` add no file system layer; they change only the configuration.
> - Remove the example image when you are done: `docker image rm relay:1.0`.
