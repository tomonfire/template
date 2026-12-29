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

1. **Anforderungen:** Bereits bestätigte und prüfbare Akzeptanzkriterien aus dem Issue wiederverwenden. Nur bei neuer komplexer/unklarer Anforderung `anforderungen` aufrufen; bei klarer kleiner Aufgabe reicht der bestehende Auftrag. Rückfragen an den Nutzer weitergeben
   und die Antworten zurückspielen. Ergebnis: Issue-Kriterien oder Pfad zu `docs/requirements/NNNN-*.md`.
2. **Kurz bestätigen lassen:** Dem Nutzer Ziel + Akzeptanzkriterien in max. 5 Zeilen zeigen. Erst nach OK weiter.
   (Bei kleinen, eindeutigen Aufgaben darf dieser Schritt entfallen.)
3. **Umsetzen** laut Abschnitt „Aufteilung“ der Spezifikation:
   - Logik/Backend → `senior-developer`, Oberfläche → `ui-ux-experte`.
   - Nur tatsächlich benötigte Spezialisten einsetzen; UI/UX nur bei UI-Änderungen. Parallel nur unabhängige Pakete (maximal zwei aktive Spezialisten), sonst nacheinander.
   - Jedem Agent nur Issue-/Spezifikationspfad, Paketnummern und konkrete Graphify-Fundstellen übergeben. Nie gesamte Dateiinhalte kopieren.
4. **Review:** `qa-reviewer` mit dem Spezifikationspfad aufrufen.
   - 🔴-Befunde → an den zuständigen Agent zurück (nur die Befunde übergeben). **Maximal 2 Runden**,
     danach dem Nutzer die offenen Punkte nennen statt weiter zu iterieren.
5. **Abschluss:** Dem Nutzer in max. 8 Zeilen berichten: was gebaut wurde, welche Kriterien erfüllt sind,
   was offen ist. Commit-Message nach Conventional Commits vorschlagen.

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
