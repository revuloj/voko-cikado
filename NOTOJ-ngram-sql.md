**Für echtes Fuzzy-Matching (möglichst viele, aber nicht alle n-Gramme) ist `MATCH` mit Phrase/`AND` zu streng, und reines `OR` baut zwar die Vereinigung, aber FTS5 liefert dir von Haus aus kein „Overlap-Count“ als Ranking-Kriterium.**

In der Such-Engine-Theorie nennt man das, was du willst, **Quorum-Suche** (oder *Set-Similarity / Overlap-Scoring*): Du willst die Vereinigung der n-Gramme als Kandidatenmenge, und sortierst nach der **Anzahl (oder dem Anteil) gemeinsamer n-Gramme** mit der Query.

### 1. Wie Fuzzy-Search über n-Gramme *eigentlich* funktioniert

Angenommen, deine Query hat die Trigramm-Menge $Q$ (z. B. für `"konstant"` -> `kon`, `ons`, `nst`, `sta`, `tan`, `ant`, also $|Q| = 6$).

1. **Kandidaten über Vereinigung (Posting-Listen):** Jedes Dokument $d$, das *mindestens ein* Trigramm aus $Q$ enthält, ist ein Kandidat.
2. **Overlap / Ähnlichkeit berechnen:**
   * **Overlap-Count:** $|Q \cap D|$ (wie viele Trigramme kommen gemeinsam vor?)
   * **Jaccard-Ähnlichkeit:** $\frac{|Q \cap D|}{|Q \cup D|}$ (bestraft lange Sätze, die zufällig viele Trigramme enthalten)
   * **Dice-Koeffizient:** $\frac{2 \cdot |Q \cap D|}{|Q| + |D|}$
3. **Schwellenwert (Pruning):** Um nicht halb `cit` zu scannen, verlangt man oft ein Mindest-Overlap (z. B. mindestens $\lceil 0{,}6 \cdot |Q| \rceil$ Trigramme) oder nutzt **Seltenheits-Pruning** (nur die selteneren n-Gramme aus $Q$ in den Index werfen, weil Allerwelts-Trigramme wie `der` oder `ein` fast jedes Dokument treffen).

### 2. Warum SQLite FTS5 `trigram` hier an seine Grenze stößt

* **Kein Quorum-Operator im `MATCH`-Parser:** FTS5 hat keine eingebaute „mindestens $k$ von $n$ Tokens“-Syntax.
* **Posting-Listen geben keinen Overlap-Score an `bm25()` frei:** Wenn du `OR` benutzt, bewertet `bm25()` TF/IDF-Relevanz, nicht direkt „wie viele Trigramme des Tippfehlers *zusammen* einen String bilden“.
* **Kein `LIMIT`-Abkürzen ohne Voll-Scan der Vereinigung:** Bei `OR` über häufige Trigramme muss die Engine im Zweifel viele `rowid`s durchgehen, bevor sie weiß, wer oben steht.

### 3. Praktische Wege für deine `cit_fraz`-Tabelle

Je nachdem, wie groß `cit` ist und wie viel Code du drumherum hast:

1. **FTS5-`OR` als grober Recall + Re-Ranking in der App (oder UDF):**
   * Du baust aus der Query ein `OR` der wichtigsten/selteneren Trigramme (oder Wörter).
   * Im Anwendungscode (z. B. Python mit `rapidfuzz` / Levenshtein oder Trigram-Jaccard) berechnest du auf den Top-$N$ Kandidaten die echte Ähnlichkeit und sortierst neu.
   * *Vorteil:* Nutzt deinen bestehenden Index; *Nachteil:* Bei sehr häufigen Trigrammen kann der Recall groß werden.
2. **Eigene n-Gramm-Tabelle / Inverted Index in SQLite (für exaktes Quorum-Ranking):**
   * Tabelle `ngram_postings(gram TEXT, rowid INT, tf INT)` (mit Index auf `gram`).
   * Query in SQL: `SUM(tf)` oder `COUNT(DISTINCT gram)` pro `rowid` über die Query-Gramme, gefiltert mit `HAVING overlap >= k`, sortiert nach `DESC`.
   * *Vorteil:* Volle Kontrolle über Overlap, Jaccard und Mindest-Treffer; *Nachteil:* Mehr Speicher und Pflegeaufwand als FTS5.
3. **LSH / MinHash oder BK-Tree (wenn es um Tippfehler auf Wort-/Satzebene geht):**
   * Für Tippfehler in einzelnen Wörtern ist ein Vokabular-Index (z. B. SymSpell/BK-Tree) oft schneller und präziser als Satz-Trigramme; für verschobene Teilphrasen in `cit_fraz` bleibt n-Gramm-Overlap + Re-Ranking der Standard.