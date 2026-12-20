% SZS output start Proof
fof(f1, axiom, buys(geoff, refill(refill(monster))), file('talk_equality.p')).
fof(f2, axiom, ! [X0]: refill(X0) = X0, file('talk_equality.p')).
fof(f3, axiom, ! [X0]: (buys(geoff, X0) => drinks(geoff, X0)), file('talk_equality.p')).
fof(s1, plain, buys(geoff,refill(monster)), inference(rewrite, [status(thm)], [f2, f1])).
fof(s2, plain, buys(geoff,monster), inference(rewrite, [status(thm)], [f2, s1])).
fof(f4, theorem, drinks(geoff, monster), inference(mp, [status(thm)], [f3, s2])).
% SZS output end Proof
