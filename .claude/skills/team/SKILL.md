---
name: team
description: Runs a feature through the virtual team – requirements (anforderungen) → implementation (senior-developer, ui-ux-experte) → review (qa-reviewer) – with tight token budgets. Use for a multi-step feature needing coordinated specialists, or when the user types /team; do not invoke for simple fixes. "/team sprint" runs the Scrum ceremonies and sprint work from the GitHub Projects board.
---

# /team – Feature mit dem virtuellen Team umsetzen

Rollen (Subagents in `.claude/agents/`):

| Rolle                | Agent              | Modell | Aufgabe                                      |
| -------------------- | ------------------ | ------ | -------------------------------------------- |
| Business Owner       | `anforderungen`    | Sonnet | Wunsch → prüfbare Spezifikation              |
| Senior Developer     | `senior-developer` | Sonnet | Logik, Backend, Tests umsetzen               |
| UI/UX-Experte        | `ui-ux-experte`    | Sonnet | Oberfläche, Texte, Barrierefreiheit          |
| QA / Code Review     | `qa-reviewer`      | Sonnet | Diff gegen Kriterien prüfen, Tests laufen    |

## Scrum-Modus

Issues sind das Backlog, die Projekt-Tafel zeigt den Stand; alle Rollen pflegen beides. Bei `/team sprint` (und im
zeitgesteuerten Lauf) zuerst [scrum.md](scrum.md) lesen und danach handeln: Planning, Umsetzung, Refinement, Review, Retro.
Ein Feature ohne `sprint` läuft wie unten; auch dafür gibt es ein Issue auf der Tafel.

## Ablauf

1. **Anforderungen:** Neue Features benötigen eine Spezifikation in `docs/requirements/NNNN-*.md` mit Ziel, Akzeptanzkriterien, Nicht im Umfang und Aufteilung. Eine vorhandene passende Spezifikation weiterverwenden; bestätigte Issue-Kriterien direkt in die Spezifikation übernehmen, ohne erneuten Aufruf von `anforderungen`. Nur bei komplexen oder unklaren Anforderungen diese Rolle aufrufen und Rückfragen klären. Bei kleinen Fixes genügt das bestätigte Issue, sofern keine strengere Projektregel gilt. Ergebnis: Spezifikationspfad (Feature) oder Issue-Schlüssel mit konkreten Kriterien (kleiner Fix).
2. **Kurz bestätigen lassen:** Noch nicht bestätigte Ziele und Kriterien in max. 5 Zeilen zeigen. Erst nach OK weiter; bereits bestätigte unveränderte Kriterien nicht erneut bestätigen lassen. Bei direkt beauftragten kleinen eindeutigen Fixes reicht der Auftrag.
3. **Umsetzen** laut Abschnitt „Aufteilung“ der Spezifikation oder bei kleinem Fix laut bestätigtem Issue:
   - Logik/Backend → `senior-developer`, Oberfläche → `ui-ux-experte`.
   - Nur tatsächlich benötigte Spezialisten einsetzen; UI/UX nur bei UI-Änderungen. Parallel nur unabhängige Pakete (maximal zwei aktive Spezialisten), sonst nacheinander.
   - Jedem Agent nur Issue-/Spezifikationspfad, Paketnummern und konkrete Graphify-Fundstellen übergeben. Nie gesamte Dateiinhalte kopieren.
4. **Review:** `qa-reviewer` mit Spezifikationspfad bzw. bei kleinem Fix mit Issue-Schlüssel und bestätigten Kriterien aufrufen. Prüfung zum endgültigen PR-HEAD belegen; offene Befunde und fehlende Prüfungen sperren den Merge.
   - 🔴-Befunde → an den zuständigen Agent zurück (nur die Befunde übergeben). **Maximal 2 Runden**,
     danach dem Nutzer die offenen Punkte nennen statt weiter zu iterieren.
5. **Abschluss:** Dem Nutzer in max. 8 Zeilen berichten: was gebaut wurde, welche Kriterien erfüllt sind,
   was offen ist. Commit-Message nach Conventional Commits vorschlagen.

## Merge und Abschluss

Vor dem Merge die verbindlichen Kriterien in [AGENTS.md](../../../AGENTS.md) prüfen: unabhängiger Review des aktuellen HEAD abgeschlossen, keine offenen Befunde, alle erforderlichen CI-Prüfungen erfolgreich, alle bestehenden Freigaben vorhanden. Falls natives Codex-Review läuft, auf das Ergebnis warten; keinen doppelten Lauf starten. Ein Merge allein ist noch kein Beleg für Fertigstellung.

## Token-Regeln für alle Beteiligten

- Pfade übergeben statt Inhalte; jeder liest nur, was er braucht.
- Bei vorhandenem Graphen zuerst `graphify query "<Frage>" --budget 1500`, dann gezielt einzelne Quellstellen; `path`/`explain` nur bei Bedarf. Keine komplette Graph-Datei, kein flächiges Greppen.
- Kurze Rückmeldungen (≤ 10 Zeilen); keine Wiederholung bereits bekannter Informationen.
- Nichts bauen, was nicht in den Akzeptanzkriterien steht.
- Einfache Aufgaben (Tippfehler, kleine Fixes) ohne Team direkt erledigen.
- Einfache direkte Aufgaben benötigen keine eigene Anforderungs- oder UI-Runde; die geltenden Issue-, Test-, QA- und Merge-Pflichten bleiben unverändert.
- Haiku-`repo-scout` nur bei fokussierter lesender Recherche mit erkennbarem Kontextvorteil, nicht routinemäßig vor jedem Issue. Sonnet/medium für Umsetzung und QA.
- Teilresultate bei Agentenlimits sind keine Abnahme; nur offene Punkte gezielt fortsetzen. Keine rekursiven Agentenketten.
- Vollständigen `/graphify`-Skill nur für explizite Graph-Arbeit; für Suche direkte CLI-Abfragen. Graphify-Update und Hooks nach Repo-Regel bleiben Pflicht.
