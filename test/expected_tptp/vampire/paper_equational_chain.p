% SZS output start Proof
fof(f1, axiom, ! [X0]: g(X0) = f(X0), file('paper_equational_chain.p')).
fof(f2, axiom, ! [X0]: f(X0) = X0, file('paper_equational_chain.p')).
fof(s1, plain, g(g(a)) = f(g(a)), inference(instantiate, [status(thm)], [f1])).
fof(s2, plain, g(g(a)) = f(f(a)), inference(rewrite, [status(thm)], [f1, s1])).
fof(s3, plain, g(g(a)) = f(a), inference(rewrite, [status(thm)], [f2, s2])).
fof(f3, theorem, g(g(a)) = a, inference(rewrite, [status(thm)], [f2, s3])).
% SZS output end Proof
