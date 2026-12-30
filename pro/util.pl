/* -*- Mode: Prolog -*- */

:- module(util,[
          ngrams/3,
          ngram_count/4,
	      show_stats/0
]).

%! ngram_count(+NGramoj,+Atom,+Valoro0,-Nombro) is det
%
% Redonas kiel =Nombro= la nombron de ngramoj el
% =NGrams= trovitaj en Atom. =Valoro0= estas la
% baza nombro por kalkulado, komence nulo.
ngram_count([],_,C,C).
ngram_count([NGram|More],Atom,C,Count) :-
    once((
	sub_atom(Atom,_,_,_,NGram),
	C1 is C+1
	;
	C1=C
    )),
    ngram_count(More,Atom,C1,Count).
  
%! ngrams(+Atom,+Len,-NGramoj) is det
%
% Dishakas =Atom= en n-gramojn kun la longo =N=.
ngrams(Atom,Len,NGrams) :- 
  setof(NGram,A^B^sub_atom(Atom,B,Len,A,NGram),NGrams).
    
debug_ngrams(Atom1,Atom2,N) :-
    normalize(Atom1,A1),
    downcase_atom(Atom2,A2),
    ngrams(A1,N,NGrams1),
    ngrams(A2,N,NGrams2),
    ord_intersection(NGrams1,NGrams2,CommonNGrams),
    debug(ekzfnt(ngram),'~q',[CommonNGrams]).

normalize(Sercho,Sercxo) :-
    downcase_atom(Sercho,Sercxo).


show_stats :-
    \+ show_mem_stats,
    statistics(atoms,Atoms),
%     statistics(heapused,Heap),
    statistics(agc,AGC),
    statistics(agc_time,AGCTime),
    statistics(agc_gained,AGCGained),
    format(atom(Stats),'atoms: ~d agc: ~d time: ~1fs gained: ~d~n',[Atoms,AGC,AGCTime,AGCGained]),
    debug(sercho(stats),'~w',[Stats]).
  
		   
show_mem_stats :-
    current_prolog_flag(pid, PID),
    format(atom(StatFile),'/proc/~d/status',PID),
    open(StatFile,read,In,[]),
    repeat,
    read_line_to_codes(In,L),
    (
     L \= end_of_file
     ->	(atom_codes(Line,L),
	atomic_list_concat([Key,Value],':',Line),
	(memberchk(Key,['VmPeak','VmSize','VmHWM','VmRSS'])
	 -> (
		 normalize_space(atom(Val),Value),
		 debug(sercho(stats),'~w: ~w',[Key,Val])
		 %format('~w: ~w   ',[Key,Val])
	     )
	 ; true))
     ; close(In), !),
    fail.

atom_stat :-
    statistics(atoms, Count),
    statistics(atom_space, Bytes),
    MB is Bytes / (1024 * 1024),
    format('Atoms: ~D, Atom-Space: ~2f MB (~D bytes)~n', [Count, MB, Bytes]).    

pred_stat :-
    findall(Size-Name/Arity,
     ( current_predicate(tekstaro:Name/Arity),
       functor(Head, Name, Arity),
       predicate_property(tekstaro:Head, size(Size))
     ),
     Pairs),
   sort(1, @>=, Pairs, Sorted),
   ( length(Top, 20), append(Top, _, Sorted) -> true ; Top = Sorted ),
   maplist(writeln, Top).
