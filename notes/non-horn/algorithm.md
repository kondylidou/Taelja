# Beyond Horn, a sketch

How the translation algorithm of the paper (Algorithms 1 to 3) extends from
Horn clauses to all clauses. Nothing here is implemented. The example is
`PUZ001+1.txt`, written by hand, with a Lean version `PUZ001+1.lean` that Lean
accepts and a TPTP version `PUZ001+1.p` that GDV verifies.
`PUZ001+1_two_proofs.txt` has two earlier versions.

## Idea

A Horn clause `A1 /\ ... /\ Am => B` applied to facts gives a fact. A clause
`A1 /\ ... /\ Am => B1 \/ ... \/ Bn` with `n >= 2` gives a disjunction, and
the proof argues by cases on it.

- An electron has `m = 0` and may be a disjunction. A nucleus has `m >= 1`.
- A nucleus with `n = 0` is a goal nucleus if it comes from the negated goal.
  Its body atoms are then the goals. Otherwise it is a negative axiom.
- `Units` holds atoms, as in the paper. Each entry also records the case
  assumptions its proof uses.
- `Disj` holds the proved disjunctions, instantiated by theta.

## Algorithm

```
translate_proof(T):
  (Units, Disj, Nuclei) <- collect_leaves(T)
  theta <- the substitution derived from the input proof
  emit translate_branch(Units, Disj, Nuclei)

translate_branch(Units, Disj, Nuclei):
  loop
    if some nucleus N = A1..Am => B1 \/ .. \/ Bn, first in position order,
       has not fired in this branch and
       has every Ai theta proved by find_elec_eq(Ai theta, Units):
      block <- the blocks of the Ai, as in Algorithm 1
      n = 0, N a goal nucleus:  return block, which proves the goals
      n = 0:                    return block . "hence $false by N"
      n = 1:  add B1 theta0' to Units,  "hence B1 theta0' by N"
      n >= 2: add (B1 \/ .. \/ Bn) theta to Disj,  "hence B1 \/ .. \/ Bn by N"
      continue

    -- no nucleus can fire, so split
    drop from Disj every D with a disjunct that find_elec_eq proves
    pick D = B1 \/ .. \/ Bn in Disj
    for j = 1..n:
      block_j <- translate_branch(Units + Bj, Disj - D, Nuclei)
    return cases(D, block_1, .., block_n)

find_elec_eq(A, Units):
  try a direct match, then the recorded chains, as find_elec does
  else decide by congruence closure whether A follows from Units,
       reading an atom P as P = true
  return the unit the chain starts from, and the chain
```

On a Horn proof `Disj` stays empty, no split happens, and the procedure
behaves as Algorithm 1.

A fact proved in one case is passed only to the calls below it, never to
another case.

If every branch ends with `$false`, a last line proves each goal
`by contradiction`. If the branches end in different goal nuclei, or in
different instances of one, the cases prove only the disjunction of these
goals.

### Fresh constants

theta maps a variable that no inference binds to a fresh constant, and the
paper turns these constants back into variables. This is sound only if the
constant occurs in no clause that was used, and a case assumption is now such
a clause. From `p(c) \/ q(c)` for an arbitrary c we get neither
`forall x. p(x)` nor `forall x. q(x)`. So a fresh constant that occurs in a
case assumption stays a constant inside that case. It is printed as a
variable of the lemma that the split proves, where it stands for a fixed
element, as the variables of a Horn lemma do.

## Shape of the output

```
hoist:     a step that uses no case assumption is made before the split.

closed:    a case that ends with $false is printed as a block
             { assume Bj  ..  hence $false by N }
           If it is closed at two places or more, it becomes a lemma
             Bj => $false

inline:    a closed case that is one step by a fact Fj, with no rewrite,
           is not printed. If all closed cases are like that, print
             hence Bk  by D, F1, .., Fn

survivor:  if one case Bk stays open, print the closed cases, then
             thus Bk  by remaining case
           and continue outside any case. If this proof of Bk uses no
           outer case assumption, it is a lemma of its own.

premises:  the body atom whose proof uses the case assumption comes first.
           Algorithm 1 makes the proof of every later body atom a lemma,
           unless it is a single citation or an inline step. Such a lemma
           gets the case assumption as its body, Bj => Ai.
```

A split with two or more open cases is printed with a block for each case. If
it proves several goals, it is printed once per goal.

In the example, lemmas 13 to 15 come from `survivor` and
`by axiom 6 and axiom 10` comes from `inline`. By `premises`, lemma 15 has
`hates(charles,agatha)` before `hates(agatha,agatha)`, although axiom 5 has
them in the other order.

## New lines of the format

| Line | Meaning | Reason |
|---|---|---|
| `Obtain 11: sK0 with ... by axiom 1` | names the Skolem symbols of an existential axiom | It is `obtain` in Lean and in Isar. It is no lemma, since it has no subproof and does not follow from the axiom. |
| `fix x` | `x` is an arbitrary element, from the conjecture | It is `intro` in Lean and `fix` in Isar. |
| `{ assume A ... }` | a case | The braces show where the assumption ends. |
| `thus B` | closes a split, using the disjunction and the blocks | `hence` would continue from the `$false` of the last block. |
| `by remaining case` | all other cases are refuted | `by cases` would suggest that every case proves B. |

`Obtain` lines stand between the axioms and the lemmas, are numbered with them
and are cited by number. Each introduces all Skolem symbols of its axiom, and
a Skolem function as a function. It can then be used with its argument left
open and rewritten inside.

    Obtain 12: sK1 with hates(X,sK1(X)) => $false
      by axiom 9

`fix` is printed only for a constant of the conjecture that occurs in a
hypothesis. The conjecture `! [X] : (h(X) => q(X))` gives

    fix x
    Axiom 1: h(x)
    Goal 1: q(x)

Inside a block the case is cited `by assumption`, as in a Horn lemma. An
`assume` line is also a premise of the next `hence`.

## Lean and TPTP output

| Line | Lean | TPTP |
|---|---|---|
| `Obtain` | `obtain` on the axiom, with `Classical.axiomOfChoice` for a function | a definition of the symbol, as now |
| `fix`, hypotheses | `intro` | as now |
| split | `rcases` | a step F inside case Bj is the formula `Bj => F` |

Lean allows `obtain` and `intro` only inside a proof. So a lemma that uses a
Skolem symbol, a fixed constant or a hypothesis becomes a `have` in the
theorem of the goal. The other lemmas stay theorems.

In TPTP every step then has status `thm`, and no assumption is discharged.

## Lemma introduction

The paper makes a derived Horn clause with a head a lemma if it is used at
least twice. Two kinds of clauses are added.

- A clause with several head atoms. Each negated head atom is a goal nucleus
  of the sub-proof, and the lemma states their disjunction.
- A clause without a head, which can be used twice once there are cases. The
  lemma is `A1 /\ ... /\ Am => $false`.

## Correctness

Soundness. Every step is a hyperresolution step, a rewrite by a unit or a case
analysis on a proved disjunction. `survivor` is sound because D and the
refuted cases entail Bk.

Completeness. Let S be the leaves of the proof tree under theta. S is a finite
set of ground clauses, and it is unsatisfiable because the input proof under
theta is a ground refutation of it, as the paper's theorem assumes. Every
branch is finite, since a nucleus fires at most once in it and a split removes
a disjunction. Suppose a branch ends neither with `$false` nor with a goal
nucleus. Let I make true exactly the ground atoms that follow from the
branch's units by equational reasoning. Then I satisfies S.

- A unit electron is in the branch.
- A nucleus whose body is true in I has fired, so its head was added. It was
  not a nucleus with `n = 0`, since that would have ended the branch.
- A disjunction was split, so one disjunct is a unit of the branch, or it was
  dropped because a disjunct is true in I.

So S has a model, a contradiction.

The label sets of the paper's proof do not carry over. Its first lemma, that a
positive literal has one set of labels, all positive, fails once positive
literals are factored. The position order is therefore only a preference.

## Related work

- Baumgartner, Pelzer and Furbach, The Hyper Tableaux Calculus with Equality
  (2008). The argument above is the one behind hyper tableaux. They too
  rewrite by units only and split only when no other step applies. They split
  only instances whose head atoms share no variable, for the reason given
  under fresh constants. The paper is about proof search, not about
  translating a given proof.
- Blanchette et al., Semi-intelligible Isar Proofs from Machine-Generated
  Proofs. They contrapose the steps that depend on the negated goal, so a rule
  may be used backwards, as in `~hates(butler,c)`, hence `~hates(agatha,c)`.
  Here rules are used forwards only, and such a step is a split with a closed
  case (lemma 13). Case analysis (Section 4.3), `obtain` (5.1) and `fix` (5.2)
  are as here, and `hoist` plays the role of their zones.
- GAPT (Ebner et al.) rebuilds a proof from the ground instances a prover
  used, by a tableau-style search. This sketch does so with the instances of
  theta, and keeps the lemmas and chains of the Horn format.

## Open points

- Factoring. Taelja refuses factoring and equality factoring now, and they
  have to be read to reconstruct theta. In a random sample of 200 TPTP
  problems (100 unsatisfiable non-Horn CNF, 100 FOF theorems outside our Horn
  set, 5 s each), 9 of Vampire's 107 proofs and 5 of E's 88 use them.
- AVATAR stays off, since its proofs end in a SAT refutation that gives no
  theta directly. With it Vampire solves 117 of the sample instead of 107.
- Size. Even with `hoist`, the output can be exponentially larger than the
  input proof.
- Chains from congruence closure may be less readable than recorded ones.
- Provers name subformulas when they clausify. The new predicate symbols and
  their clauses would appear as axioms.
- In Lean, a goal theorem that holds many lemmas may be slow to check, and
  several goals that use one Skolem symbol have to share its `obtain`.
- A fresh constant in a split with several open cases inside a goal has no
  lemma whose variable it could be.
- A flag could make every closed case a lemma, as in version 1 of the earlier
  example.
