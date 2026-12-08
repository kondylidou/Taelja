% SZS output start Proof
fof(f1, axiom, ~ p, file('fof_false_hypothesis.p')).
fof(f7, assumption, p, introduced(assumption, [], [])).
fof(s1, plain, $false, inference(mp, [status(thm), assumptions([f7])], [f1, f7])).
fof(s2, plain, q, inference(contradiction, [status(thm), assumptions([f7])], [s1])).
fof(f2, theorem, p => q, inference(implies, [status(thm), discharge(implies, [f7])], [s2, f7])).
% SZS output end Proof
