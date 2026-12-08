# Skolem-free output (parked)

`skolem-free.patch` makes the text and Lean outputs free of Skolem symbols.
It is not applied. It was taken out on 8 December 2026 because the two new
line kinds, `Fix` and `obtain`, are not wanted in the proof format. The
approach has to be decided again before it comes back.

The patch is against commit `fc91c41` on branch `non-horn-sketch`. To bring
it back, run this from the repository root.

    git apply notes/skolem-free/skolem-free.patch

## What the patch does

A Skolem symbol comes from one of two places, and each is treated its own way.

An existential axiom, of the form `body => ? Ys. conjunction of atoms`, is
printed as written. Each ground instance the proof uses gets one line that
obtains witnesses `w1, w2, ...`.

    Axiom 2: h(X) => ? Y. p(X,Y)
    ...
      obtain w1 with p(x,w1)
        by axiom 2

A Skolem constant of the negated conjecture that stays in a hypothesis is
renamed `x, y, z, u, v, w, x1, ...` in the order the variables occur in the
conjecture, and listed in a first line.

    Fix x
    Axiom 1: g(a) = b
    Axiom 2: f(x) = a          (was f(esk1_0) = a)
    Goal 1: g(h(f(x))) = b     (was g(h(f(esk1_0))) = b)

In Lean a witness is `Classical.choose` on the existential axiom and its
facts are cited by projection. The TPTP output keeps the prover's Skolem
symbols with their definitions.

Where the code is

- `Translate.obtainWitnesses` and `Translate.nameFixed`, both run in `finalize`
- `TptpConvert.existentialRule` reads the existential axioms
- `Obtain` in `ProofLine`, `AExists` in `Axiom`, `inFixed` in `ProofInput`
- `Emitter.inlineObtains` prints an obtain lemma inside the one proof that
  needs it
- `translate` is Skolem-free, `translateSkolemized` feeds the TPTP output

## State when it was parked

- No flag, on by default.
- 8 text goldens and their 8 Lean modules change. Vampire `ALG210+2`,
  `SET886+1`, `agda_vampire_ze_uniq`, `fof_skolem_definition`. E `CSR117+1`,
  `LCL888+1`, `MGT001+1`, `fof_equational_hypothesis`. No TPTP golden changes.
- 5 new handcrafted tests, `fof_witness_pair`, `_rewrite`, `_nested`,
  `_fixed`, `_shared`, with text, Lean and TPTP goldens.
- All 219 suite proofs match their goldens in the three formats. Lean accepts
  the 13 changed or new modules. GDV says VerifiedGood on the 5 new TPTP
  derivations. `cabal test` itself was not run.
- Evaluation, FOF. 727 of the 728 proofs that translated before still do
  within 40 s, and 114 get a `Fix` line. The last one is `SYO525+1.018` by
  Vampire, a 41 MB proof that takes minutes.

## To do

Format, to decide first

- `Fix` and `obtain` are not wanted. Two alternatives were on the table.
  Write the witness step as an ordinary `hence p(x,w1) by axiom 2` and drop
  the `Fix` line. Or name no witness at all and prove a lemma for an
  arbitrary element, to which the existential axiom is applied, as in Geoff
  Sutcliffe's proof of `PUZ001+1` (see `notes/non-horn`).

Cases the patch does not cover

- An existential axiom used without instantiating its universal variable,
  as `! [X] : ? [Y] : p(X,Y)` with `X` left open. This fails with a message,
  and it translated before the patch. It needs a way to name an arbitrary
  element.
- An existential under an equivalence, as `element(X) <=> ? [Y] : ...` in
  `ALG210+2`. It is not read as a rule, so its Skolem function stays.
- Rewriting inside a Skolem term, and a conditional equation that comes from
  an existential axiom. Both fail with a message.
- The TPTP output still uses Skolem symbols.
- `--horn-problem` rejects existential axioms.
- The non-Horn proof of `PUZ001+1`, which needs case splits on top of this.
- The paper does not describe any of it.

Found on the way, independent of the patch

- When `$false` comes from a clause that is an axiom and not the negated
  goal, the goal follows by contradiction. The goal then keeps its variable.
  For the conjecture `! [X] : (h(X) => q(X))` it prints `Goal 1: q(X)` beside
  the hypothesis on the Skolem constant. Lean and TPTP read the variable as
  universal, so the proof is sound, but the goal should be stated on the
  constant.
- When the axioms alone are contradictory, Vampire and E leave the conjecture
  out of the proof. A negative axiom is then taken for the negated goal. For
  `p(a)`, `~p(a)` and the conjecture `! [X] : q(X)` the output is
  `Goal 1: p(a)` with one axiom. That reading is right for CNF and UEQ
  problems, where the negated conjecture is often given as an axiom, and
  wrong for a FOF problem with a conjecture of its own.
