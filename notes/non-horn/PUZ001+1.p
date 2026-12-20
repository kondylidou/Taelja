% SZS output start Proof
fof(pel55_1, axiom, ? [X]: (lives(X) & killed(X,agatha)), file('Problems/PUZ/PUZ001+1.p')).
fof(pel55_3, axiom, ! [X]: (lives(X) => (X = agatha | X = butler | X = charles)), file('Problems/PUZ/PUZ001+1.p')).
fof(pel55_4, axiom, ! [X,Y]: (killed(X,Y) => hates(X,Y)), file('Problems/PUZ/PUZ001+1.p')).
fof(pel55_5, axiom, ! [X,Y]: (killed(X,Y) => ~ richer(X,Y)), file('Problems/PUZ/PUZ001+1.p')).
fof(pel55_6, axiom, ! [X]: (hates(agatha,X) => ~ hates(charles,X)), file('Problems/PUZ/PUZ001+1.p')).
fof(pel55_7, axiom, ! [X]: (X != butler => hates(agatha,X)), file('Problems/PUZ/PUZ001+1.p')).
fof(pel55_8, axiom, ! [X]: (~ richer(X,agatha) => hates(butler,X)), file('Problems/PUZ/PUZ001+1.p')).
fof(pel55_9, axiom, ! [X]: (hates(agatha,X) => hates(butler,X)), file('Problems/PUZ/PUZ001+1.p')).
fof(pel55_10, axiom, ! [X]: ? [Y]: ~ hates(X,Y), file('Problems/PUZ/PUZ001+1.p')).
fof(pel55_11, axiom, agatha != butler, file('Problems/PUZ/PUZ001+1.p')).
fof(sk0_def, definition, ? [X]: (lives(X) & killed(X,agatha)) => (lives(sK0) & killed(sK0,agatha)), introduced(definition, [new_symbols(definition, [sK0])], [])).
fof(sk1_def, definition, ! [X]: (? [Y]: ~ hates(X,Y) => ~ hates(X,sK1(X))), introduced(definition, [new_symbols(definition, [sK1])], [])).
fof(obtain_11, plain, lives(sK0) & killed(sK0,agatha), inference(mp, [status(thm)], [sk0_def, pel55_1])).
fof(obtain_12, plain, ! [X]: ~ hates(X,sK1(X)), inference(mp, [status(thm)], [sk1_def, pel55_10])).
fof(s1, plain, sK1(butler) = butler | hates(agatha,sK1(butler)), inference(instantiate, [status(thm)], [pel55_7])).
fof(s2, plain, hates(agatha,sK1(butler)) => hates(butler,sK1(butler)), inference(mp, [status(thm)], [pel55_9])).
fof(s3, plain, hates(agatha,sK1(butler)) => $false, inference(mp, [status(thm)], [obtain_12, s2])).
fof(lemma_13, lemma, sK1(butler) = butler, inference(remaining_case, [status(thm)], [s1, s3])).
fof(s4, plain, richer(butler,agatha) | hates(butler,butler), inference(instantiate, [status(thm)], [pel55_8])).
fof(s5, plain, hates(butler,butler) => hates(butler,sK1(butler)), inference(rewrite, [status(thm)], [lemma_13])).
fof(s6, plain, hates(butler,butler) => $false, inference(mp, [status(thm)], [obtain_12, s5])).
fof(lemma_14, lemma, richer(butler,agatha), inference(remaining_case, [status(thm)], [s4, s6])).
fof(s7, plain, sK0 = agatha | sK0 = butler | sK0 = charles, inference(mp, [status(thm)], [pel55_3, obtain_11])).
fof(s8, plain, sK0 = butler => killed(butler,agatha), inference(rewrite, [status(thm)], [obtain_11])).
fof(s9, plain, sK0 = butler => $false, inference(mp, [status(thm)], [pel55_5, s8, lemma_14])).
fof(s10, plain, sK0 = charles => killed(charles,agatha), inference(rewrite, [status(thm)], [obtain_11])).
fof(s11, plain, sK0 = charles => hates(charles,agatha), inference(mp, [status(thm)], [pel55_4, s10])).
fof(s12, plain, hates(agatha,agatha), inference(mp, [status(thm)], [pel55_7, pel55_11])).
fof(s13, plain, sK0 = charles => $false, inference(mp, [status(thm)], [pel55_6, s12, s11])).
fof(lemma_15, lemma, sK0 = agatha, inference(remaining_case, [status(thm)], [s7, s9, s13])).
fof(pel55, theorem, killed(agatha,agatha), inference(rewrite, [status(thm)], [lemma_15, obtain_11])).
% SZS output end Proof
