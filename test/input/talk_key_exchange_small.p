% The case study of the talk slides, a key exchange without authentication,
% modeled as Horn clauses in the style of Blanchet. att(M) means that the
% attacker can know the message M. The attacker knows its own key, can
% encrypt for Bob, and can decrypt with a key it knows. Bob answers any key
% he receives with the secret, encrypted under that key. The direct proof
% of att(s) is the attack.
fof(own_key, axiom, att(kc)).
fof(encrypt_for_bob, axiom, ! [X] : (att(X) => att(aenc(X,pkb)))).
fof(bob, axiom, ! [X] : (att(aenc(X,pkb)) => att(senc(s,X)))).
fof(decrypt, axiom, ! [X,Y] : ((att(senc(X,Y)) & att(Y)) => att(X))).
fof(c, conjecture, att(s)).
