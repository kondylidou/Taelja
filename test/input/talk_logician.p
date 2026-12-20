% The opening example of the talk slides. Geoff is a logician, he buys a
% Monster, and he drinks what he buys. A logician who drinks a Monster proves
% a theorem. The baseline is Vampire's proof with --selection 2, the
% refutation the slides show, whose first resolution step needs unification.
% The conjecture comes before the implications on purpose, the order decides
% which refutation Vampire finds.
fof(a1, axiom, logician(geoff)).
fof(a2, axiom, buys(geoff,monster)).
fof(c, conjecture, proves(geoff,theorem)).
fof(a3, axiom, ! [Y] : (buys(geoff,Y) => drinks(geoff,Y))).
fof(a4, axiom, ! [X] : ((drinks(X,monster) & logician(X)) => proves(X,theorem))).
