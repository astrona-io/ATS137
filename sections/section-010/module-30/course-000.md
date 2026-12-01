# Image Layers

An image looks like one file in the image list, but it is built from parts. Each part is a layer: a read-only set of file system changes. Knowing the layers explains why images share disk space, why deleting a file in a later build step does not make an image smaller, and where an image's settings come from.

This module opens images up. You see the layers that a Dockerfile creates, read them with `docker history`, and read the settings of an image with `docker image inspect`.

## What you will learn

After this module, you can:

- explain what a layer is and which Dockerfile instructions create one;
- explain how images share layers and why a deleted file still takes space;
- read the build steps and their sizes with `docker history`;
- count the layers of an image and read its settings with `docker image inspect`;
- print single fields with Go templates such as `{{len .RootFS.Layers}}` and `{{json .Config.Env}}`.

## How the module is laid out

**An Image Is A Stack Of Layers** builds a small image and shows which steps add layers. **Read Layers With docker history** reads each build step and its size. **Read The Image Configuration With docker image inspect** reads the settings that Docker Engine uses when it starts a container. After that part, a graded lab asks you to take an image apart.

## Before you start

You should be able to list local images and read an image name, a tag and an image ID. You should know that a Dockerfile is a text file with build instructions, and that `docker build -t name:tag .` builds an image from the Dockerfile in the current folder.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine. You are logged in as `student`, who may run `docker` without `sudo`. The images `alpine:3.24.4`, `nginx:1.30.8-alpine` and `python:3.14.10-slim` are pulled, and the folder `~/layers` holds the example Dockerfile of the pages. Nothing in the playground is graded.

<!-- astrona:playground -->
