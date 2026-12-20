% SZS output start Proof
fof(f1, axiom, ! [X0]: f(X0) = X0, file('talk_algorithm.p')).
fof(f2, axiom, ! [X0]: g(X0) = f(X0), file('talk_algorithm.p')).
fof(f3, axiom, ! [X0, X1]: ((g(X0) = X0 & g(X1) = X1) => p(X0, X1)), file('talk_algorithm.p')).
fof(lemma_4, lemma, ! [X] : g(X) = X, inference(rewrite, [status(thm)], [f1, f2])).
fof(s1, plain, g(a) = a, inference(instantiate, [status(thm)], [lemma_4])).
fof(s2, plain, g(b) = b, inference(instantiate, [status(thm)], [lemma_4])).
fof(f4, theorem, p(a, b), inference(mp, [status(thm)], [f3, s1, s2])).
% SZS output end Proof
