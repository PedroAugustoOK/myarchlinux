import csv
import importlib.util
import unittest
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('dependency_query', ROOT / 'tools/dependency_query.py')
query = importlib.util.module_from_spec(spec)
spec.loader.exec_module(query)

class GraphTests(unittest.TestCase):
    def test_bidirectional_paths_and_cycle(self):
        edges = [{'source':'a','target':'b'}, {'source':'b','target':'c'}, {'source':'c','target':'a'}]
        forward = list(query.paths(edges, 'a', max_depth=3))
        self.assertEqual([x[0] for x in forward], ['b', 'c', 'a'])
        self.assertTrue(forward[-1][2])
        self.assertEqual([x[0] for x in query.paths(edges, 'c', reverse=True, max_depth=2)], ['b', 'a'])

    def test_type_filter_cli(self):
        out = subprocess.check_output([sys.executable, str(ROOT / 'tools/dependency_query.py'),
                                       'state.settings', '--depth', '1', '--types', 'INVOKES'], text=True)
        self.assertIn('--INVOKES-->', out)
        self.assertNotIn('--PERSISTS-->', out)

    def test_curated_graph_integrity(self):
        nodes = query.load(query.BASE / 'functional-nodes.csv')
        edges = query.load(query.BASE / 'functional-edges.csv')
        ids = [n['id'] for n in nodes]
        self.assertEqual(len(ids), len(set(ids)))
        for e in edges:
            self.assertIn(e['source'], ids); self.assertIn(e['target'], ids)
            self.assertTrue(all(e.values()))
            self.assertIn(e['status'], {'SOURCE-CONFIRMED', 'VERIFIED', 'PENDING'})
            self.assertIn(e['confidence'], {'HIGH', 'MEDIUM', 'LOW'})

if __name__ == '__main__': unittest.main()
