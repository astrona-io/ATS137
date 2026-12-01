# Registries, Image Names, Tags And Digests

Every image on your machine came from somewhere. Most came from a registry, a server that stores images and hands them out. The image name tells Docker Engine which registry to ask, which repository to look in and which version to fetch.

This module takes an image name apart and explains each piece. You learn why a tag can point to a different image tomorrow, while a digest always names exactly the same content. You then pull images by tag and by digest, and push your own tags to a registry.

## What you will learn

After this module, you can:

- explain what a registry, a repository, a tag and a digest are;
- read a full image name and fill in the parts Docker adds by default;
- find images on Docker Hub with `docker search`;
- pull an image by tag or by digest with `docker pull`;
- tag an image for another registry and push it with `docker push`.

## How the module is laid out

**Registries And Image Names** takes a name such as `nginx:1.30.8-alpine` apart and shows where Docker looks for it. **Tags And Digests** explains the difference between a name that can move and a name that cannot. **Push And Pull With A Registry** uses a private registry on the machine to push, list and pull images. After that part, a graded lab asks you to pull from a registry, record a digest and push a second tag.

## Before you start

You should be able to list local images with `docker image ls` and read the `IMAGE` and `ID` columns. You should know that a tag such as `3.24.4` names one image in a repository such as `alpine`, and that the image ID is a SHA-256 hash of the image.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine. You are logged in as `student`, who may run `docker` without `sudo`. The images `registry:3.1.2`, `alpine:3.24.4`, `busybox:1.37.0` and `nginx:1.30.8-alpine` are pulled, and a private registry runs in a container named `registry` on `localhost:5000`. Nothing in the playground is graded.

<!-- astrona:playground -->
