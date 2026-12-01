# Remove Images And Reclaim Space

Images pile up. Every pull, every build and every new version leaves something on the disk, and a build server or a laptop can run out of space within weeks. Removing images is easy, but removing the wrong one can stop a deployment or delete the only copy of a build.

This module shows how to clean up with care. You learn the difference between removing a name and deleting an image, why Docker refuses some removals, what dangling images are and how to prune them, and how to read the disk usage of Docker Engine.

## What you will learn

After this module, you can:

- remove image names and images with `docker image rm`;
- explain why Docker Engine refuses to delete an image that a container uses or that has several names;
- find dangling images and remove them with `docker image prune`;
- choose between `docker image prune` and `docker image prune -a`;
- read disk usage with `docker system df` and know what `docker system prune` removes.

## How the module is laid out

**Remove Images With docker image rm** shows what happens to names, images and containers when you remove an image. **Dangling Images And docker image prune** finds images without a name and removes them in one step. **Reclaim Space With docker system df** reads the disk usage and shows the cleanup commands for the whole machine. After that part, a graded lab asks you to clean up a machine without breaking a running container.

## Before you start

You should be able to list local images and read their names and IDs. You should know that `docker tag` adds a name to an image, that one image can have several names, and that a container is started from an image with `docker run`.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine. You are logged in as `student`, who may run `docker` without `sudo`. The images `alpine:3.24.4`, `busybox:1.37.0`, `nginx:1.30.8-alpine` and `redis:8.8.4-alpine` are pulled. The repository `scratch-pad` has two tags, two dangling images exist, and a container named `web` runs from `nginx:1.30.8-alpine`. Nothing in the playground is graded.

<!-- astrona:playground -->
