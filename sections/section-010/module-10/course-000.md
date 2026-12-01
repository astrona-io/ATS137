# List Local Images

Before Docker Engine starts a container, it needs the image on the machine. Over time, a machine collects many images: some you pulled yourself, some that a build or a script pulled for you. Knowing what is there is the first step to using images well and to keeping the disk clean.

This module shows how to read the list of local images. You learn what each column of `docker image ls` means, why one image can appear under several names, and how to print only the rows and fields you need.

## What you will learn

After this module, you can:

- list the images on a machine with `docker image ls` and its short forms;
- read the columns `IMAGE`, `ID`, `DISK USAGE`, `CONTENT SIZE` and `EXTRA`;
- tell an image ID from a repository and a tag, and find tags that share one image;
- print full IDs, only IDs, or chosen fields with `--no-trunc`, `-q` and `--format`;
- narrow the list with `--filter`.

## How the module is laid out

**What docker image ls Shows** runs the command and explains each column. **Tags, IDs And Sizes** looks at images with more than one name and at the two size columns. **Filter And Format The List** prints only the rows and fields you need, the way scripts use the command. After that part, a graded lab asks you to read IDs and tags from a machine.

## Before you start

You need a shell and basic shell skills: running a command, reading its output and saving output to a file with `>`. You should know that a container is an isolated process started from an image, and that Docker Engine (`dockerd`) is the background service that the `docker` command talks to.

## Your playground

The playground is an Ubuntu 24.04 virtual machine with Docker Engine installed. You are logged in as `student`, who may run `docker` without `sudo`. The images `hello-world:latest`, `alpine:3.24.4`, `busybox:1.37.0`, `nginx:1.30.8-alpine` and `python:3.14.10-slim` are already pulled. Nothing in the playground is graded.

<!-- astrona:playground -->
