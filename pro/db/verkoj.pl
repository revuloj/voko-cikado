/* -*- Mode: Prolog -*- */
:- module(db_revo,[
    search_eo/2,
    search_trd/2,
    search_eo_html/2,
    search_eo_json/2,
    search_trd_html/2
    /*,
    homonimoj_sen_ref/1,
    homonimoj_sen_ref_json/1*/
]).

:- use_module(library(prosqlite)).

%:- use_module(pro(param_checks)).
:- use_module(pro(db/util)).


:- initialization(connect).

db_file('sql/verkoj.db').

/***
CREATE TABLE cit (
  cit_vrk VARCHAR(5) NOT NULL,
  cit_nro INTEGER,
  cit_lok VARCHAR(255),
  cit_fraz TEXT NOT NULL
);
***/

connect :-
    db_file(CitDBFile),
    sqlite_connect(CitDBFile,citdb,[ext(''),alias(citdb)]).

frazo_add(Vrk,Nro,Lok,Fraz) :-
    replace_apos(Fraz,Farz1),
    replace_apos(Lok,Lok1),
    format(atom(Ins),'insert into submeto (cit_vrk,cit_nro,cit_lok,cit_fraz) values (''~w'',''~w'',''~w'',x''~w'');',[Vrk,Nro,Lok1,Fraz1]),
    debug(db(verkoj),'~q',[Ins]),
    sqlite_query(citdb,Ins,row(1)).

%frazo_find_3gram(Sercho,Trovo) :- ...

%frazo_find_regex(Sercho,Trovo) :- ...

    
