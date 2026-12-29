---
name: effizienz-check
description: Prüft den Tokenverbrauch und schlägt eine sparsame Strategie für das nächste Issue vor.
disable-model-invocation: true
---

# /effizienz-check

Nur lesend, ohne zusätzliche Subagenten. Vor einem größeren Issue oder wenn ein Limit droht:

1. Nutze verfügbare Nutzungsdaten (5-Stunden-/Wochenfenster, Modell, Agenten); falls nicht verfügbar, als unbekannt kennzeichnen. `/context` zeigt Kontextverbrauch; `/cost` bzw. die Nutzungsanzeige liefert Schätzwerte. Keine erfundenen Einsparungen.
2. Prüfe, ob Graphify mit einer konkreten Frage und `--budget 1500` eine Quelltextsuche verkürzen kann. Graphify-Vollpipeline nur für gezielt angeforderte Graph-Arbeit.
3. Entscheide: direkt erledigen, einzelner Spezialist oder mehrere Rollen bei echten Abhängigkeiten. Sonnet/medium als Standard; Haiku nur für lesende Routine-Aufgaben. Erforderliche QA nicht weglassen.
4. Bei langem Verlauf: Zwischenstand (Issue, Akzeptanzkriterien, betroffene Dateien, Prüfergebnisse, offene Punkte) sichern und gezielt `/compact` empfehlen. Neues, unabhängiges Issue in neuer Sitzung; ein Kontextreset setzt Nutzungsgrenzen nicht zurück.
5. Liefere maximal 6 Zeilen: Ist-Stand, größter erkennbarer Verbrauchstreiber, Rollen/Modell, Graphify-Frage, nächster Schritt, ggf. Grenze. Keine Änderungen ohne Auftrag.
