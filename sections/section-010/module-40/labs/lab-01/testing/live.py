def dangling():
    return docker('image', 'ls', '-q', '--filter', 'dangling=true').stdout.split()

# The extra tags are gone; the images behind them stay.
if wants('tags-removed'):
    for tag in ('old-137-0401:1.0', 'old-137-0401:2.0'):
        assert not exists('image', tag), f'The tag {tag} still exists'
    for image in ('alpine:3.24.4', 'busybox:1.37.0'):
        assert exists('image', image), f'The image {image} was removed, but only the old-137-0401 tags had to go'

# No untagged image is left.
if wants('dangling-pruned'):
    left = dangling()
    assert not left, f'{len(left)} dangling images are left'

# The cleanup left the running container and its image alone.
if wants('in-use-kept'):
    assert not dangling(), 'Clean up the dangling images first'
    running('keep-137-0401')
    assert exists('image', 'nginx:1.30.8-alpine'), 'The image nginx:1.30.8-alpine was removed'

# The image count from docker system df, after the cleanup.
if wants('image-count'):
    text = read_file(STUDENT / 'images-137-0401.txt')
    assert text.isdigit(), f'images-137-0401.txt must hold only a number, not {text!r}'
    rows = docker('system', 'df', '--format', '{{.Type}}\t{{.TotalCount}}').stdout.splitlines()
    expected = [row.split('\t')[1] for row in rows if row.startswith('Images\t')]
    assert expected and text == expected[0], f'images-137-0401.txt holds {text}, but docker system df reports {expected[0] if expected else "nothing"}'
