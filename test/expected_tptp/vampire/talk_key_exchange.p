% SZS output start Proof
fof(f1, axiom, ! [X0]: (att(X0) => att(pk(X0))), file('talk_key_exchange.p')).
fof(f2, axiom, ! [X0, X1]: ((att(X0) & att(X1)) => att(aenc(X0, X1))), file('talk_key_exchange.p')).
fof(f3, axiom, ! [X0, X1]: ((att(aenc(X0, pk(X1))) & att(X1)) => att(X0)), file('talk_key_exchange.p')).
fof(f4, axiom, ! [X0, X1]: (att(sign(X0, X1)) => att(X0)), file('talk_key_exchange.p')).
fof(f5, axiom, ! [X0, X1]: ((att(senc(X0, X1)) & att(X1)) => att(X0)), file('talk_key_exchange.p')).
fof(f6, axiom, att(skC), file('talk_key_exchange.p')).
fof(f7, axiom, att(pk(skB)), file('talk_key_exchange.p')).
fof(f8, axiom, ! [X0]: (att(pk(X0)) => att(aenc(sign(k(X0), skA), pk(X0)))), file('talk_key_exchange.p')).
fof(f9, axiom, ! [X0]: (att(aenc(sign(X0, skA), pk(skB))) => att(senc(s, X0))), file('talk_key_exchange.p')).
fof(s1, plain, ! [X] : (att(X) => att(X)), inference(assumption, [status(thm)], [])).
fof(s2, plain, ! [X] : (att(X) => att(pk(X))), inference(mp, [status(thm)], [f1, s1])).
fof(s3, plain, ! [X] : (att(X) => att(aenc(sign(k(X),skA),pk(X)))), inference(mp, [status(thm)], [f8, s2])).
fof(s4, plain, ! [X] : (att(X) => att(X)), inference(assumption, [status(thm)], [])).
fof(lemma_10, lemma, ! [X] : (att(X) => att(sign(k(X),skA))), inference(mp, [status(thm)], [f3, s3, s4])).
fof(s5, plain, att(sign(k(skC),skA)), inference(mp, [status(thm)], [lemma_10, f6])).
fof(lemma_11, lemma, att(k(skC)), inference(mp, [status(thm)], [f4, s5])).
fof(s6, plain, att(sign(k(skC),skA)), inference(mp, [status(thm)], [lemma_10, f6])).
fof(s7, plain, att(aenc(sign(k(skC),skA),pk(skB))), inference(mp, [status(thm)], [f2, s6, f7])).
fof(s8, plain, att(senc(s,k(skC))), inference(mp, [status(thm)], [f9, s7])).
fof(f10, theorem, att(s), inference(mp, [status(thm)], [f5, s8, lemma_11])).
% SZS output end Proof
