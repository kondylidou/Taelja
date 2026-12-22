% The first example of the paper. Vampire rewrites the negated goal down to
% an instance of an axiom, so the goal is an axiom continued by rewrites
% only, which is printed as one equality chain.
fof(a1, axiom, ! [X] : g(X) = f(X)).
fof(a2, axiom, ! [X] : f(X) = X).
fof(c, conjecture, g(g(a)) = a).
