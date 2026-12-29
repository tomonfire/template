# CLAUDE.md

@AGENTS.md

## Nur für Claude Code

- **Team:** `/team` führt ein Feature durch Anforderungen → Umsetzung → Review. Subagents in `.claude/agents/`:
  `anforderungen` (Sonnet), `senior-developer`, `ui-ux-experte`, `qa-reviewer` (Sonnet).
- Der Skill `/graphify` liegt in `.claude/skills/graphify/`; Hooks in `.claude/settings.json` erinnern an `graphify query`.
- Persönliche Einstellungen gehören in `.claude/settings.local.json` bzw. `CLAUDE.local.md` (beide gitignored).

## Token-Effizienz (Claude Code)

- Sonnet mit mittlerem Denkaufwand ist Standard. Für fokussierte lesende Routine-Recherche nur bei Bedarf den Haiku-`repo-scout` nutzen; für komplexe Entscheidungen gezielt eskalieren.
- Graphify zuerst: bei vorhandenem `graphify-out/graph.json` `graphify query "<konkrete Frage>" --budget 1500`, bei Abhängigkeiten `graphify path`/`explain`; danach nur relevante Quellstellen prüfen. Kein vollständiges Graph-JSON/Report ohne begründeten Bedarf. Den ausführlichen `/graphify`-Skill nur gezielt aufrufen, nicht für normale Abfragen; bei fehlendem Graphen gezielt suchen und Graph-Aufbau nach geltender Repository-Regel veranlassen. Graph-Hooks und vorgeschriebene Aktualisierung bleiben unverändert.
- Ein Issue pro Sitzung; nach Meilensteinen gezielt kompaktieren, keine vollständigen Logs, Spezifikationen oder Browser-Snapshots an Agenten kopieren. Keine unnötigen Agentenketten; bestehende Tests, Sicherheits-, Jira/Issue-, Review- und Freigaberegeln bleiben Pflicht. Bei Teilresultat/Turn-Limit offene Punkte dokumentieren und gezielt fortsetzen, niemals als fertig melden.
- Optional `/effizienz-check` zur lesenden Nutzungsdiagnose vor größeren Aufgaben. Ein Kontextreset setzt kein Nutzungslimit zurück.
