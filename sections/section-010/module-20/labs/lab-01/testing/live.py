ACCEPT = ', '.join([
    'application/vnd.oci.image.index.v1+json',
    'application/vnd.docker.distribution.manifest.list.v2+json',
    'application/vnd.oci.image.manifest.v1+json',
    'application/vnd.docker.distribution.manifest.v2+json',
])

def registry_digest(tag):
    """The digest the lab registry reports for a tag, or None."""
    request = urllib.request.Request(
        f'http://127.0.0.1:5000/v2/web-137-0201/manifests/{tag}',
        method='HEAD', headers={'Accept': ACCEPT})
    try:
        with urllib.request.urlopen(request, timeout=5) as response:
            return response.headers.get('Docker-Content-Digest')
    except OSError:
        return None

# The image is on the machine under its full registry name.
if wants('pulled'):
    assert exists('image', 'localhost:5000/web-137-0201:1.0'), 'The image localhost:5000/web-137-0201:1.0 is not on this machine'

# The digest of tag 1.0 as the registry reports it.
if wants('digest-recorded'):
    answer = read_file(STUDENT / 'web-digest-137-0201.txt')
    expected = registry_digest('1.0')
    assert expected, 'The lab registry does not answer for web-137-0201:1.0'
    assert answer == expected, f'web-digest-137-0201.txt holds {answer!r}, not the digest of web-137-0201:1.0'

# The second tag in the registry names the same manifest.
if wants('stable-pushed'):
    stable = registry_digest('stable')
    assert stable, 'The lab registry has no tag stable for web-137-0201'
    assert stable == registry_digest('1.0'), 'The tag stable points to another image than tag 1.0'
