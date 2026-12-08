% SZS output start Proof
fof(f1, axiom, p, file('fof_contradictory_axioms.p')).
fof(f2, axiom, ~ p, file('fof_contradictory_axioms.p')).
fof(s1, plain, $false, inference(mp, [status(thm)], [f2, f1])).
fof(f3, theorem, q, inference(contradiction, [status(thm)], [s1])).
% SZS output end Proof
