% The running example of the algorithm part of the talk slides. Vampire
% derives g(X) = X once and uses it twice, so it becomes a lemma, and the
% goal is proved by one have/hence block that cites the lemma twice.
fof(a1, axiom, ! [X] : f(X) = X).
fof(a2, axiom, ! [X] : g(X) = f(X)).
fof(a3, axiom, ! [X,Y] : ((g(X) = X & g(Y) = Y) => p(X,Y))).
fof(c, conjecture, p(a,b)).
