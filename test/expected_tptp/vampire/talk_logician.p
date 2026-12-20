% SZS output start Proof
fof(f1, axiom, logician(geoff), file('talk_logician.p')).
fof(f2, axiom, buys(geoff, monster), file('talk_logician.p')).
fof(f5, axiom, ! [X0]: (buys(geoff, X0) => drinks(geoff, X0)), file('talk_logician.p')).
fof(f6, axiom, ! [X0]: ((drinks(X0, monster) & logician(X0)) => proves(X0, theorem)), file('talk_logician.p')).
fof(s1, plain, drinks(geoff,monster), inference(mp, [status(thm)], [f5, f2])).
fof(f3, theorem, proves(geoff, theorem), inference(mp, [status(thm)], [f6, s1, f1])).
% SZS output end Proof
