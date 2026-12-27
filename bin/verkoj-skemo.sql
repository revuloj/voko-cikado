
-- vrk(mt,...) - vd. tekstaro.pl
-- txt(mt:1,'Genezo','biblio/malnova/01biblio.gen.utf')
-- cit(mt:1,'3:14','Kaj Dio la Eternulo diris al la..').
-- aut(m2:1,'Funebro sen dio','Anna Loewenstein').
-- nro(sr9:1,'164','1994'). -- numero/jaro de revuo
-- bib(Bib,Tit,Aut,Url). -- el Revo bibliogr.xml

CREATE TABLE cit(
  rowid INTEGER PRIMARY KEY,
  cit_vrk VARCHAR(5) NOT NULL,
  cit_nro INTEGER,
  cit_lok VARCHAR(255),
  cit_fraz TEXT NOT NULL
);

CREATE INDEX inx_vrk_nro ON cit(cit_vrk,cit_nro);

CREATE VIRTUAL TABLE cit_fts USING fts5(
  cit_fraz,
  content='cit',
  content_rowid='rowid',
  tokenize='trigram'
);


-- Triggers to keep the FTS index up to date.
CREATE TRIGGER cit_ai AFTER INSERT ON cit BEGIN
  INSERT INTO cit_fts(rowid, cit_fraz) VALUES (new.rowid, new.cit_fraz);
END;
CREATE TRIGGER cit_ad AFTER DELETE ON cit BEGIN
  INSERT INTO cit_fts(cit_fts, rowid, cit_fraz) VALUES('delete', old.rowid, old.cit_fraz);
END;
CREATE TRIGGER cit_au AFTER UPDATE ON cit BEGIN
  INSERT INTO cit_fts(cit_fts, rowid, cit_fraz) VALUES('delete', old.rowid, old.cit_fraz);
  INSERT INTO cit_fts(rowid,cit_fraz) VALUES (new.rowid, new.cit_fraz);
END;

-- INSERT INTO cit_fts(rowid, cit_fraz) VALUES (1, 'Erster Beispielsatz');
-- SELECT rowid, cit_fraz FROM cit_fts WHERE cit_fraz MATCH 'Beispiel';
-- SELECT rowid, cit_fraz, bm25(cit_fts) AS score FROM cit_fts WHERE cit_fts MATCH '"jarcento"' ORDER BY CASE WHEN cit_fraz LIKE '%jarcento%' THEN 0 ELSE 1 END, bm25(cit_fts) ASC LIMIT 20;

-- regex: https://antonz.org/sqlean-regexp/
