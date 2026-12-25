"""Turns the failed tests of a `flutter test --file-reporter json:<file>`
report into GitHub annotations (::error), shown on the run and the pull
request without opening the logs. Run by the CI when the tests fail:

    python3 tool/annotate_test_failures.py build/test-report.json
"""
import json
import sys


def escape(text):
    # GitHub's workflow command syntax.
    return text.replace('%', '%25').replace('\r', '%0D').replace('\n', '%0A')


def escape_property(text):
    return escape(text).replace(':', '%3A').replace(',', '%2C')


def main(path):
    tests, errors, failed = {}, {}, []
    with open(path, encoding='utf-8') as report:
        for line in report:
            try:
                event = json.loads(line)
            except ValueError:
                continue
            kind = event.get('type')
            if kind == 'testStart':
                test = event['test']
                tests[test['id']] = (test['name'], test.get('url') or '')
            elif kind == 'error':
                errors.setdefault(event['testID'], []).append(event['error'])
            elif kind == 'testDone' and event.get('result') != 'success':
                if not event.get('skipped'):
                    failed.append(event['testID'])

    for test_id in failed:
        name, url = tests.get(test_id, ('unknown test', ''))
        message = '\n'.join(errors.get(test_id, ['(no message)']))
        # The first lines say what failed; the whole trace is in the logs.
        lines = message.strip().splitlines()[:15]
        where = url.rsplit('/', 1)[-1] if url else ''
        title = f'Test failed: {name}' + (f' ({where})' if where else '')
        print(f'::error title={escape_property(title)}::{escape(chr(10).join(lines))}')

    print(f'{len(failed)} failed test(s) annotated', file=sys.stderr)


if __name__ == '__main__':
    main(sys.argv[1])
