# Beyond Horn, a sketch

A sketch of how the translation algorithm of the paper (Algorithms 1 to 3)
extends from Horn clauses to all clauses. The worked example is
`PUZ001+1_two_proofs.txt`. Nothing here is implemented.

## Why Horn needs no cases

A Horn clause is a rule `A1 /\ ... /\ Am => B`. Applied to facts it gives a
fact, so every line of a proof is one atom. A clause with two positive
literals, `A1 /\ ... /\ Am => B1 \/ B2`, gives a disjunction instead, and
the proof has to argue by cases on it.

## Definitions

A clause is `A1 /\ ... /\ Am => B1 \/ ... \/ Bn`.

- An electron has `m = 0`. It may now be a disjunction.
- A nucleus has `m >= 1`. Its head may be a disjunction.
- A closing nucleus has `n = 0`. A goal nucleus comes from the negated
  goal, and its body atoms are the goals. Any other one is a negative axiom.
- `Units` holds atoms as before. Each entry also records the case
  assumptions its proof uses.
- `Disj` holds the proved disjunctions, as ground instances under theta.

## Algorithm

```
translate_proof(T):
  (Units, Disj, Nuclei) <- collect_leaves(T)
  theta <- the substitution derived from the input proof
  emit translate_branch(Units, Disj, Nuclei)

translate_branch(Units, Disj, Nuclei):
  loop
    -- a step of Algorithm 1
    if some nucleus N = A1..Am => B1 \/ .. \/ Bn, first in position order,
       has not fired in this branch and
       has every Ai theta proved by find_elec_eq(Ai theta, Units):
      block <- the blocks of the Ai, as in Algorithm 1, each followed by
               its chain as "hence .. by rw .." lines
      n = 0, N a goal nucleus:  return block, which proves the goals
      n = 0:                    return block . "hence $false by N"
      n = 1:  add B1 theta' to Units,  "hence B1 theta' by N"
      n >= 2: add (B1 \/ .. \/ Bn) theta to Disj,  "hence B1 \/ .. \/ Bn by N"
      continue

    -- no step applies, so split
    drop from Disj every D with a disjunct that find_elec_eq proves
    pick D = B1 \/ .. \/ Bn in Disj
    for j = 1..n:
      block_j <- translate_branch(Units + Bj, Disj - D, Nuclei)
    return cases(D, block_1, .., block_n)

find_elec_eq(A, Units):
  if A follows from Units by equational reasoning,
     an atom P being read as P = true:
    return the unit that the chain starts from, and the chain
  fail
```

`find_elec_eq` replaces `find_elec`. It works on the ground instances under
theta, where congruence closure decides the question and gives the chain.
It tries a direct match and the chains recorded in the input proof first.
On a Horn proof `Disj` stays empty, no split happens, and the procedure
behaves as Algorithm 1.

A unit added in one case is passed only to the recursive calls below it, so
a fact of one case is never used in another. The tableau paper needs the
same care for its simplification rule (its Section 4.2).

A branch ends with `$false` or with the goals of one goal nucleus. If the
proof has one goal nucleus, the cases prove its goals. If it has several, or
uses one at several instances, the cases prove the disjunction of what the
branches reach.

### Fresh constants

theta maps a variable that no inference binds to a fresh constant, and
theta' turns such constants back into variables when a head is stored. A
disjunction `p(c) \/ q(c)` with a fresh c holds for every c, but its cases
do not. `forall x. (p(x) \/ q(x))` does not give `forall x. p(x)` or
`forall x. q(x)`. So a constant shared by two disjuncts of a split stays a
constant in the statement of the disjunction and inside its cases, and
theta' must not turn it into a variable there. The simple rule is to keep
every fresh constant that occurs in a case assumption. The tableau paper
splits only on instances whose head atoms share no variable, which it calls
pure, for the same reason (the soundness proof of its Split rule).

### Rules that shape the output

```
hoist:     a step that uses no case assumption is made before the split.

survivor:  if exactly one case Bk of D stays open, D proves Bk. Print the
           closed cases, then
             hence Bk  by cases
           and continue with the steps of the open case, outside any case.

inline:    a closed case that is one step by a fact Fj, with no rewrite,
           is not printed.
           If all closed cases are like that, print
             hence Bk  by D, F1, .., Fn

closed:    a closed case that takes several steps is printed as a case
           block that ends with $false. If the same case is closed at two
           places or more, it becomes a lemma  Bj => $false, proved once
           and cited like an Fj.
```

`hoist` keeps a nucleus from firing once in every branch, so the output
depends little on the order of the splits. It is the role of the zones in
the redirection paper.

With these rules the output is determined, and for the example it is
version 2. The lemma in `closed` follows the paper's criterion for lemma
introduction, a clause used at least twice. No case of the example is
closed twice, so it has no such lemma. Version 1 of the example shows what
a flag would give that makes every closed case a lemma.

A split with two or more open cases is printed as a case block for every
case. To avoid cases for such a split, a proof would need lines that state
a disjunction and steps that replace one disjunct of it, as in Section 4.3
of the redirection paper.

## Correctness

Soundness. Every step is a hyperresolution step, a rewrite by a unit or a
case analysis on a proved disjunction. Generalizing a fresh constant is
sound under the restriction above. The output rules only rearrange steps, and
`survivor` is sound because D and the refuted disjuncts entail Bk.

Completeness. Under theta the leaves of the proof tree are a finite set S
of ground clauses, unsatisfiable with equality. Every branch is finite, as
each nucleus fires at most once in it and each split removes a disjunction.
Suppose a branch ends neither with `$false` nor with a goal nucleus. Let I
make true exactly the ground atoms that follow by equational reasoning from
the ground instances of the branch's units. Then I satisfies every clause
of S.

- A unit electron is in the branch.
- If all body atoms of a nucleus are true in I, `find_elec_eq` proved
  them, so the nucleus fired. A closing nucleus did not fire. Otherwise its
  head, an atom or a disjunction, was added.
- A disjunction, given or added, was split, so one disjunct is a unit of
  the branch, or it was dropped because a disjunct is true in I.

So S has a model, a contradiction.

The correctness argument of the paper, with its label sets, does not carry
over. Its first lemma, that the ancestors of a positive literal are all
positive and form one set, fails once positive literals are factored or a
clause has several of them. The position order is therefore only a
preference here. It is not needed for correctness.

The model argument is the one behind hyper tableaux. The general calculus,
for clauses with variables and with ordering restrictions on the rewrites,
is in Baumgartner, Pelzer and Furbach, The Hyper Tableaux Calculus with
Equality (2008), sound by its Theorem 4.3 and complete by Theorem 4.5. It
extends a branch by rewriting with the branch's positive unit equations and
by splitting positive clauses. Its Section 3 notes that superposition
between non-unit clauses is not needed, because of splitting. So chains
rewrite by units only, as in the Horn format. Its prover also splits only
when no other step applies, as the loop above does. That paper is about
proof search. It does not treat the translation of a given proof.

S is unsatisfiable because the input proof, instantiated by theta, is a
ground refutation from S. This is the assumption of the paper's correctness
theorem, and the implementation has to reconstruct theta, with the caveat
stated in the paper's implementation section.

## Lemma introduction

The paper turns a derived Horn clause that is used at least twice into a
lemma, by translating its derivation with its variables as constants, its
body atoms as assumptions and its negated head as the goal. This carries over. For a
derived clause with several head atoms, each negated head atom is a goal
nucleus of the sub-proof, and the lemma states their disjunction.

## Relation to proof redirection

Blanchette et al., Semi-intelligible Isar Proofs from Machine-Generated
Proofs, redirect a refutation by contraposition. A proved disjunction opens a
case analysis (their Section 4.3), as here. They remove the nesting of a
case analysis in which only one branch does any work, which `survivor` and
`inline` do here for a split with one open case. They introduce Skolem
symbols with `obtain` (Section 5.1), as the example does.

Redirection contraposes the inferences that depend on the negated goal, so
its output may use a rule backwards and state a negative fact. The
algorithm here uses rules forwards only. A backward step such as

    have ~hates(butler,sK1(butler))
    hence ~hates(agatha,sK1(butler))   by axiom 9

appears here as a split whose other case closes (lemma 12 of the example).

## Relation to expansion proofs

GAPT (Ebner et al., cited in the paper's related work) rebuilds a readable
proof from the ground instances a prover used, by a tableau-style search.
The sketch does the same with the instances theta gives, restricted to
forward steps and splits, and keeps the lemma and chain structure of the
Horn format.

## Open points

- Whether to offer version 1 as a flag. The algorithm prints version 2.
- A lemma `Bj => $false` is proved by assuming Bj and deriving `$false`.
  The proof as a whole is direct, but such a lemma is a small proof by
  contradiction.
- The chains that congruence closure returns may be less readable than the
  ones the prover recorded.
- Size. Without `hoist` a nucleus may fire in many branches, and even with
  it a tableau can be exponentially larger than a resolution proof.
- Several goal nuclei or goal instances give a disjunction of goals. A
  clause of the negated conjecture with a positive literal is a hypothesis
  and is listed with the axioms, as now.
- Provers name subformulas when they clausify a non-Horn problem. The new
  predicate symbols and their defining clauses would appear as axioms.
- Format. `case` blocks, `by case`, `by cases`, the `inline` step, `obtain`
  and constants fixed for a split, in the text, Lean and TPTP output.
