# Images And Registries

Every container starts from an image. An image is a read-only set of file system layers plus settings, such as the command to run and the environment variables. Docker Engine keeps the images you use on your machine, and it downloads new ones from a registry, a server that stores and shares images.

Images take disk space, and their names can be confusing at first. One image can have many names, and one name can point to a different image tomorrow than today. To work safely with images, you need to read their names, know where they come from, see what is inside them and remove the ones you no longer need.

In this section, you first list the images on your machine. You then learn how an image name is built, how tags and digests differ, and how to pull and push images. After that, you look inside an image at its layers and settings. Finally, you remove images and reclaim disk space.

## What you will learn

The section moves from what is already on your machine to the registry and back:

- **List Local Images.** Read the `docker image ls` list, tell an image ID from a tag, and filter and format the list.
- **Registries, Image Names, Tags And Digests.** Read a full image name, pull by tag or by digest, and tag and push an image to a registry.
- **Image Layers.** See the layers of an image with `docker history` and its settings with `docker image inspect`.
- **Remove Images And Reclaim Space.** Remove tags and images, clean up dangling images, and read disk usage with `docker system df`.

## How this section works

Each module has a private, ungraded playground: an Ubuntu 24.04 virtual machine with Docker Engine and the images of the module already pulled. You can follow every command of the pages there.

Each module also has a graded lab right after the part it practises. The lab gives you a short task in a fresh virtual machine, and the platform checks the result. A short knowledge check closes each module, and a final quiz closes the section.

## By the end of this section

You will be able to:

- list local images, filter the list and print only the fields you need;
- read an image name and say which part is the registry, the repository and the tag;
- pull an image by tag or by digest, and tag and push it to a registry;
- read the layers and settings of an image;
- remove images and dangling images without breaking running containers, and read `docker system df`.
