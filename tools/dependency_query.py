#!/usr/bin/env python3
"""Query curated dependency edges (consumer -> dependency), not removal safety."""
import argparse
import csv
from collections import deque
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent / 'docs/audits'

def load(path):
    with path.open(newline='', encoding='utf-8') as f:
        return list(csv.DictReader(f))

def paths(edges, start, reverse=False, max_depth=5):
    """All simple paths up to max_depth, preserving conditions and evidence."""
    queue = deque([(start, [], {start})])
    while queue:
        node, path, seen = queue.popleft()
        if len(path) >= max_depth:
            continue
        for edge in edges:
            if edge['source' if not reverse else 'target'] != node:
                continue
            nxt = edge['target' if not reverse else 'source']
            new = path + [edge]
            yield nxt, new, nxt in seen
            if nxt not in seen:
                queue.append((nxt, new, seen | {nxt}))

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('node')
    parser.add_argument('--reverse', action='store_true', help='show indexed actors targeting this node')
    parser.add_argument('--depth', type=int, default=3, choices=range(1, 7))
    parser.add_argument('--include-pending', action='store_true')
    parser.add_argument('--types', help='comma-separated relation types to traverse, e.g. READS,BINDS')
    args = parser.parse_args()
    nodes = {n['id'] for n in load(BASE / 'functional-nodes.csv')}
    if args.node not in nodes:
        parser.error('unknown node: ' + args.node)
    edges = load(BASE / 'functional-edges.csv')
    if not args.include_pending:
        edges = [e for e in edges if e['status'] != 'PENDING']
    if args.types:
        wanted = {value.strip().upper() for value in args.types.split(',') if value.strip()}
        edges = [e for e in edges if e['type'] in wanted]
    for end, path, cycle in paths(edges, args.node, args.reverse, args.depth):
        print(f"{args.node} -> {end}{' [cycle]' if cycle else ''}")
        for e in path:
            print(f"  {e['source']} --{e['type']}--> {e['target']} | {e['condition']} | {e['status']}/{e['confidence']} | {e['evidence']}")
    print('Only indexed edges are shown; conditions may be incompatible and absence is not proof of no dependency.')

if __name__ == '__main__':
    main()
