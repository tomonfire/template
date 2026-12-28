# 5. Scrum-Tafel für jedes Projekt

Datum: 2026-12-28

## Status

Accepted

## Kontext

Gearbeitet wird agil nach Scrum, die Issues sind das Backlog. GitHub kopiert beim Template weder Projects noch Secrets.

## Entscheidung

`scripts/setup-project-board.sh` legt je Repo ein GitHub Project an: Status Backlog, Sprint, In Arbeit, Review, Fertig;
Felder Priorität, Story Points, Sprint; Ansichten Backlog, Board, Aktueller Sprint; 2-Wochen-Sprints von Donnerstag
bis Mittwoch. Es läuft bei der Einrichtung mit (`setup-github.sh`, `bootstrap.sh`) und lässt sich beliebig oft ausführen.

## Konsequenzen

Kein Token im Repository. Der Zugang braucht einmal das Recht `project`. Ein Repo, das nur über „Use this template“
entsteht, bekommt die Tafel erst mit der Einrichtung. Die eingebauten Automatiken gibt es nur in der Oberfläche.
