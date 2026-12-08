% SZS output start Proof
fof(f1, axiom, p, file('fof_goal_is_axiom.p')).
fof(f2, theorem, p, inference(instantiate, [status(thm)], [f1])).
% SZS output end Proof
