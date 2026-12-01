def number(name):
    text = read_file(STUDENT / name)
    assert text.isdigit(), f'{name} must hold only a number, not {text!r}'
    return int(text)

# The number of file system layers in the image.
if wants('layer-count'):
    answer = number('layers-137-0301.txt')
    expected = len(inspect('image', 'report-137-0301:1.0')['RootFS']['Layers'])
    assert answer == expected, f'layers-137-0301.txt holds {answer}, but the image has another number of layers'

# The value of one environment variable in the image configuration.
if wants('env-value'):
    answer = read_file(STUDENT / 'port-137-0301.txt')
    env = inspect('image', 'report-137-0301:1.0')['Config']['Env']
    values = [item.split('=', 1)[1] for item in env if item.startswith('REPORT_PORT=')]
    assert values, 'The image report-137-0301:1.0 has no REPORT_PORT'
    assert answer == values[0], f'port-137-0301.txt holds {answer!r}, not the value of REPORT_PORT'

# The full CREATED BY text of the history row with the largest size.
if wants('largest-step'):
    answer = read_file(STUDENT / 'largest-137-0301.txt')
    rows = docker('history', '--no-trunc', '--human=false', '--format', '{{.Size}}\t{{.CreatedBy}}', 'report-137-0301:1.0').stdout
    sizes = [line.split('\t', 1) for line in rows.splitlines() if '\t' in line]
    expected = max(sizes, key=lambda row: int(row[0]))[1].strip()

    def plain(text):
        return text.removesuffix('# buildkit').strip()

    assert plain(answer) == plain(expected), f'largest-137-0301.txt holds {answer!r}, not the step that added the largest layer'
