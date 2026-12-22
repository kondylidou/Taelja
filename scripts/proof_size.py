#!/usr/bin/env python3
"""Compare the length of the refutations of the evaluation with their translations.

For each taelja=ok row of results.csv, count the steps of proof.tstp and of
taelja.txt. A step of a refutation is an inference. A step of a translation
is a have, and or hence line or a step of an equality chain. Print per prover
the number of proofs, the total steps and the increase.

Usage
  proof_size.py [--output-dir eval_out]
"""
import argparse
from collections import defaultdict
from pathlib import Path

from eval import read_results

ROOT = Path(__file__).resolve().parent.parent
STEP = ('have ', 'and ', 'hence ', '= {')


def input_steps(tstp):
    """The number of inferences in a TSTP refutation."""
    return sum(l.count('inference(') for l in tstp.splitlines() if not l.startswith('%'))


def output_steps(txt):
    """The number of proof steps in a translated proof."""
    return sum(l.strip().startswith(STEP) for l in txt.splitlines())


def steps(evaldir):
    """The pairs of input and output steps of the translated proofs, by prover."""
    by_prover = defaultdict(list)
    for r in read_results(evaldir):
        if r['taelja'] == 'ok':
            d = evaldir / r['category'] / r['problem'] / r['prover']
            pair = (input_steps((d / 'proof.tstp').read_text(errors='replace')),
                    output_steps((d / 'taelja.txt').read_text(errors='replace')))
            by_prover[r['prover']].append(pair)
            by_prover['all'].append(pair)
    return by_prover


def main():
    """Print the total steps of every prover and of all proofs."""
    p = argparse.ArgumentParser()
    p.add_argument('--output-dir', default='eval_out', help='the evaluation directory')
    by_prover = steps((ROOT / p.parse_args().output_dir).resolve())
    print(f"{'prover':8} {'proofs':>6} {'input':>8} {'output':>8} {'increase':>8}")
    for prover in ('e', 'twee', 'vampire', 'all'):
        pairs = by_prover[prover]
        total_in, total_out = sum(i for i, _ in pairs), sum(o for _, o in pairs)
        print(f"{prover:8} {len(pairs):6} {total_in:8} {total_out:8} {total_out / total_in - 1:8.1%}")


if __name__ == '__main__':
    main()
