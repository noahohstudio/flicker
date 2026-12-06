#!/usr/bin/env python3
"""Keep a day's record for the marketing dashboard (marketing/dashboard/).

Every agent calls this when it starts and finishes, so the dashboard shows where the chain is.

    python3 marketing/tools/day.py step 2026-12-18 research running
    python3 marketing/tools/day.py step 2026-12-18 research done --file research.md --line "Cosmos posted a film"
    python3 marketing/tools/day.py product 2026-12-18 a --format "Same moment" --file a/reel.mp4 \
        --poster a/poster.jpg --line "A wipe from Apple's photo to ours" --status "Waiting on you"
    python3 marketing/tools/day.py status 2026-12-18 a Yes
    python3 marketing/tools/day.py note 2026-12-18 "Standby: starts when the pre-order is live"

Files go in marketing/days/<date>/; paths given here are relative to that folder. It also keeps
marketing/days/index.json, the list of days the dashboard reads.
"""
import argparse, datetime, json, os

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', 'days'))
STEPS = ['research', 'hooks', 'strategy', 'script', 'factcheck', 'video', 'framecheck', 'caption', 'replies',
         'send', 'approval', 'post', 'analytics', 'lessons']
STATES = ['off', 'next', 'running', 'done', 'waiting', 'failed']
STATUSES = ['Making', 'Waiting on you', 'Yes', 'Revise', 'Posted', 'Not used']


def now():
    return datetime.datetime.now().astimezone().isoformat(timespec='minutes')


def load(date):
    path = os.path.join(ROOT, date, 'day.json')
    if os.path.exists(path):
        return json.load(open(path))
    return {'date': date, 'note': '', 'steps': {s: {'state': 'off'} for s in STEPS}, 'products': []}


def save(day):
    folder = os.path.join(ROOT, day['date'])
    os.makedirs(folder, exist_ok=True)
    tmp = os.path.join(folder, 'day.json.tmp')
    json.dump(day, open(tmp, 'w'), indent=1)
    os.replace(tmp, os.path.join(folder, 'day.json'))
    days = sorted({d for d in os.listdir(ROOT) if os.path.exists(os.path.join(ROOT, d, 'day.json'))}, reverse=True)
    json.dump({'days': days}, open(os.path.join(ROOT, 'index.json'), 'w'), indent=1)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest='cmd', required=True)
    s = sub.add_parser('step'); s.add_argument('date'); s.add_argument('step', choices=STEPS)
    s.add_argument('state', choices=STATES); s.add_argument('--file'); s.add_argument('--line')
    r = sub.add_parser('product'); r.add_argument('date'); r.add_argument('id')
    for k in ('format', 'file', 'poster', 'line', 'caption', 'platforms'):
        r.add_argument('--' + k)
    r.add_argument('--status', choices=STATUSES, default='Making')
    t = sub.add_parser('status'); t.add_argument('date'); t.add_argument('id'); t.add_argument('status', choices=STATUSES)
    t.add_argument('--note')
    n = sub.add_parser('note'); n.add_argument('date'); n.add_argument('text')
    a = p.parse_args()

    day = load(a.date)
    if a.cmd == 'step':
        st = day['steps'].setdefault(a.step, {})
        st.update({'state': a.state, 'at': now()})
        if a.file: st['file'] = a.file
        if a.line: st['line'] = a.line
    elif a.cmd == 'product':
        item = next((x for x in day['products'] if x['id'] == a.id), None)
        if not item:
            item = {'id': a.id}; day['products'].append(item)
        for k in ('format', 'file', 'poster', 'line', 'caption'):
            if getattr(a, k): item[k] = getattr(a, k)
        if a.platforms: item['platforms'] = [x.strip() for x in a.platforms.split(',')]
        item['status'] = a.status; item['at'] = now()
    elif a.cmd == 'status':
        item = next(x for x in day['products'] if x['id'] == a.id)
        item['status'] = a.status; item['at'] = now()
        if a.note: item['note'] = a.note
    elif a.cmd == 'note':
        day['note'] = a.text
    save(day)


if __name__ == '__main__':
    main()
