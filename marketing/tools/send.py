#!/usr/bin/env python3
"""Text a finished batch to Noah's phone through Messages on this Mac.

    python3 marketing/tools/send.py 2026-12-18 --dry-run
    python3 marketing/tools/send.py 2026-12-18

Noah, Dec 4: "i also want you to send them to my number when possible ... with a single line regarding what the
difference is between the batch". It sends one text: the date and the batch's line (day.json "batch", or the
products' lines), then each finished video as an attachment. The number is read from marketing/.private/noah.md and
never printed, logged or written anywhere else. Only the main marketing session runs this, and only for a finished
batch. --dry-run prints what would be sent, without the number.
"""
import json, os, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
DAYS = os.path.join(HERE, '..', 'days')
PRIVATE = os.path.join(HERE, '..', '.private', 'noah.md')


def number():
    text = open(PRIVATE).read()
    m = re.search(r'Phone[^:]*:\s*(\+[\d ]{10,})', text)
    if not m:
        sys.exit('No phone number in marketing/.private/noah.md')
    return re.sub(r'\s', '', m.group(1))


def batch(date):
    day = json.load(open(os.path.join(DAYS, date, 'day.json')))
    ready = [p for p in day.get('products', []) if p.get('status') == 'Waiting on you' and p.get('file')]
    if not ready:
        sys.exit('Nothing waiting on Noah for ' + date)
    line = day.get('batch', {}).get('line') or ' / '.join(f"{p.get('format', p['id'])}: {p.get('line', '')}" for p in ready)
    files = [os.path.abspath(os.path.join(DAYS, date, p['file'])) for p in ready]
    return f'Flecker, {date}. {len(ready)} to look at. {line}', files


def send(to, text, files):
    # Messages: the text first, then each video. The number travels only as an argument to osascript.
    script = '''on run argv
  set theNumber to item 1 of argv
  set theText to item 2 of argv
  tell application "Messages"
    set theService to 1st account whose service type = iMessage
    set theBuddy to participant theNumber of theService
    send theText to theBuddy
    repeat with i from 3 to count of argv
      send (POSIX file (item i of argv)) to theBuddy
    end repeat
  end tell
end run'''
    subprocess.run(['osascript', '-e', script, to, text, *files], check=True, capture_output=True)


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    text, files = batch(sys.argv[1])
    if '--dry-run' in sys.argv:
        print(text); [print(' ', f) for f in files]
    else:
        send(number(), text, files)
        print('Sent:', text)
