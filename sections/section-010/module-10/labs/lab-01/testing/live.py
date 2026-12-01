def lines(name):
    return {line.strip() for line in read_file(STUDENT / name).splitlines() if line.strip()}

def tags():
    listed = docker('image', 'ls', 'tools-137-0101', '--format', '{{.ID}} {{.Repository}}:{{.Tag}}').stdout.split('\n')
    return [line.split() for line in listed if line.strip()]

# The full ID, as docker image inspect prints it.
if wants('nginx-id'):
    answer = read_file(STUDENT / 'nginx-id-137-0101.txt')
    expected = inspect('image', 'nginx:1.30.8-alpine')['Id']
    assert answer == expected, f'nginx-id-137-0101.txt holds {answer!r}, not the full ID of nginx:1.30.8-alpine'

# Every tag of the repository, one per line.
if wants('tools-tags'):
    answer = lines('tools-137-0101.txt')
    expected = {name for _, name in tags()}
    assert expected, 'The repository tools-137-0101 has no images'
    assert answer == expected, f'tools-137-0101.txt lists {sorted(answer)}, not {sorted(expected)}'

# The tags with the same image ID as tools-137-0101:1.0.
if wants('shared-id'):
    answer = lines('same-137-0101.txt')
    listed = tags()
    first = [image_id for image_id, name in listed if name == 'tools-137-0101:1.0']
    assert first, 'The image tools-137-0101:1.0 is missing'
    expected = {name for image_id, name in listed if image_id == first[0]}
    assert answer == expected, f'same-137-0101.txt lists {sorted(answer)}, not the tags that share one image'
