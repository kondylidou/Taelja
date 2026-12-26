#!/usr/bin/env python3
"""Measure how many derived clauses of the refutations have several literals.

For each taelja=ok row of results.csv, take the clauses that proof.tstp derives
by an inference and count their literals. The empty clause and formulas that
are no clauses are left out. Print per category the number of refutations, the
share of clauses with several literals over all refutations together, and the
mean of that share per refutation.

Usage
  clause_width.py [--output-dir eval_out]
"""
import argparse
import re
from collections import defaultdict
from pathlib import Path

from eval import read_results

ROOT = Path(__file__).resolve().parent.parent
ENTRY = re.compile(r'^\s*(?:cnf|fof|tff)\(', re.M)
QUANTIFIER = re.compile(r'!\s*\[[^\]]*\]\s*:')
NO_CLAUSE = re.compile(r'&|=>|<=|\?|<~>|~\s*\(|~\s*!')

def derived(tstp):
    """The formulas that a TSTP refutation derives by an inference."""
    text = '\n'.join(l for l in tstp.splitlines() if not l.startswith('%'))
    starts = [m.start() for m in ENTRY.finditer(text)] + [len(text)]
    for a, b in zip(starts, starts[1:]):
        entry = text[a:b]
        i = entry.find('inference(')
        parts = entry[:i].rstrip().rstrip(',').split(',', 2)
        if i >= 0 and len(parts) == 3:
            yield parts[2]

def literals(formula):
    """The number of literals of a clause, 0 for the empty clause, None for other formulas."""
    f = QUANTIFIER.sub('', formula)
    if NO_CLAUSE.search(f):
        return None
    if f.replace('(', ' ').replace(')', ' ').strip() in ('$false', ''):
        return 0
    return f.count('|') + 1

def widths(evaldir):
    """Per category, a pair of clause count and wide clause count for each refutation."""
    by_cat = defaultdict(list)
    for r in read_results(evaldir):
        if r['taelja'] == 'ok':
            d = evaldir / r['category'] / r['problem'] / r['prover']
            ns = [n for n in map(literals, derived((d / 'proof.tstp').read_text(errors='replace'))) if n]
            # a refutation that derives only the empty clause has nothing to count
            if ns:
                pair = (len(ns), sum(n >= 2 for n in ns))
                groups = (r['category'], 'all') if r['category'] == 'UEQ' else (r['category'], 'not UEQ', 'all')
                for g in groups:
                    by_cat[g].append(pair)
    return by_cat

def main():
    """Print the share of clauses with several literals for every category."""
    p = argparse.ArgumentParser()
    p.add_argument('--output-dir', default='eval_out', help='the evaluation directory')
    by_cat = widths((ROOT / p.parse_args().output_dir).resolve())
    print(f"{'category':8} {'proofs':>6} {'clauses':>8} {'pooled':>7} {'per proof':>9}")
    for cat in ('HNE', 'HEQ', 'UEQ', 'FOF', 'TFF', 'not UEQ', 'all'):
        pairs = by_cat[cat]
        total, wide = sum(c for c, _ in pairs), sum(w for _, w in pairs)
        mean = sum(w / c for c, w in pairs) / len(pairs)
        print(f"{cat:8} {len(pairs):6} {total:8} {wide / total:7.1%} {mean:9.1%}")

if __name__ == '__main__':
    main()
