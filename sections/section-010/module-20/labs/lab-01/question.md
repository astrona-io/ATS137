# Pull From A Registry And Push A Second Tag

A private registry runs on `localhost:5000`. It holds the repository `web-137-0201` with the tag `1.0`. The machine does not have that image name yet.

1. Pull `localhost:5000/web-137-0201:1.0` to the machine.
2. Write the digest of `web-137-0201:1.0` as the registry reports it (`sha256:` and 64 hexadecimal characters) to `/home/student/web-digest-137-0201.txt`.
3. Publish the same image in the registry under the tag `stable`, so that `localhost:5000/web-137-0201:stable` and `localhost:5000/web-137-0201:1.0` have the same digest.

You are done when the registry lists the tags `1.0` and `stable` for `web-137-0201` with one digest.

Do not stop or replace the container `registry`, and do not push other images to it.
