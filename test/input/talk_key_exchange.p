% The case study of the talk slides, a simplified Denning-Sacco key
% distribution protocol, modelled with Horn clauses as in Blanchet's
% protocol analysis.
%   A -> B   aenc(sign(k, skA), pk(skB))
%   B -> A   senc(s, k)
% att(M) means that the attacker can know the message M. The goal att(s)
% holds, and its proof is the attack. The baseline is the refutation by
% Vampire that the slides show. Vampire finds another one if the axioms are
% reordered.

% What the attacker can compute
fof(public_key, axiom, ! [X] : (att(X) => att(pk(X)))).
fof(encrypt, axiom, ! [M,K] : ((att(M) & att(K)) => att(aenc(M,K)))).
fof(decrypt, axiom, ! [M,K] : ((att(aenc(M,pk(K))) & att(K)) => att(M))).
fof(open_signature, axiom, ! [M,K] : (att(sign(M,K)) => att(M))).
fof(symmetric_decrypt, axiom, ! [M,K] : ((att(senc(M,K)) & att(K)) => att(M))).

% What the attacker knows at the start
fof(own_key, axiom, att(skC)).
fof(key_of_bob, axiom, att(pk(skB))).

% What the honest agents send. Alice starts a session with anyone, and k(X)
% is the key she creates for the agent whose secret key is X.
fof(alice, axiom, ! [X] : (att(pk(X)) => att(aenc(sign(k(X),skA),pk(X))))).
fof(bob, axiom, ! [K] : (att(aenc(sign(K,skA),pk(skB))) => att(senc(s,K)))).

fof(secrecy, conjecture, att(s)).
