% SZS output start Proof
fof(f1, axiom, att(kc), file('talk_key_exchange_small.p')).
fof(f2, axiom, ! [X0]: (att(X0) => att(aenc(X0, pkb))), file('talk_key_exchange_small.p')).
fof(f3, axiom, ! [X0]: (att(aenc(X0, pkb)) => att(senc(s, X0))), file('talk_key_exchange_small.p')).
fof(f4, axiom, ! [X0, X1]: ((att(senc(X0, X1)) & att(X1)) => att(X0)), file('talk_key_exchange_small.p')).
fof(s1, plain, att(aenc(kc,pkb)), inference(mp, [status(thm)], [f2, f1])).
fof(s2, plain, att(senc(s,kc)), inference(mp, [status(thm)], [f3, s1])).
fof(f5, theorem, att(s), inference(mp, [status(thm)], [f4, s2, f1])).
% SZS output end Proof
