% The opening example of the talk slides with an equation. Geoff buys a
% refill of a refill of a Monster, and a refill of a drink is the same drink.
% The baseline is Vampire's proof with --selection 2, the refutation the
% slides show. It rewrites the nested refills in two demodulation steps.
fof(a1, axiom, buys(geoff,refill(refill(monster)))).
fof(a2, axiom, ! [X] : refill(X) = X).
fof(a3, axiom, ! [Y] : (buys(geoff,Y) => drinks(geoff,Y))).
fof(c, conjecture, drinks(geoff,monster)).
