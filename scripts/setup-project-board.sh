#!/usr/bin/env bash
# Creates the Scrum board (GitHub Project) for a repository. Idempotent: an existing board with the
# same title is completed, never reset.
#
#   ./scripts/setup-project-board.sh              # current repo
#   ./scripts/setup-project-board.sh owner/repo
#   TITLE="My Board" SPRINT_DAY=4 SPRINT_DAYS=14 ./scripts/setup-project-board.sh
#
# Status: Backlog, Sprint, In Arbeit, Review, Fertig. Fields: Priorität, Story Points, Sprint.
# Views: Backlog (table), Board, Aktueller Sprint. Sprints: 2 weeks, Thursday to Wednesday.
#
# Requires: gh with the "project" scope (gh auth refresh -s project), jq.
set -euo pipefail

command -v gh >/dev/null || { echo "gh CLI is required: https://cli.github.com" >&2; exit 1; }
command -v jq >/dev/null || { echo "jq is required" >&2; exit 1; }

REPO="${1:-$(gh repo view --json nameWithOwner -q .nameWithOwner)}"
OWNER="${REPO%%/*}"
TITLE="${TITLE:-${REPO#*/}}"
SPRINT_DAY="${SPRINT_DAY:-4}"   # ISO weekday of the first sprint day: 1 = Monday … 4 = Thursday
SPRINT_DAYS="${SPRINT_DAYS:-14}"

gh project list --owner "$OWNER" --limit 1 >/dev/null 2>&1 \
  || { echo "No access to GitHub Projects. Run: gh auth refresh -s project" >&2; exit 1; }

step() { printf '\n==> %s\n' "$*"; }
gql() { gh api graphql --input - <<<"$1"; }

step "Board \"$TITLE\" for $REPO"
number="$(gh project list --owner "$OWNER" --limit 100 --format json \
  | jq -r --arg t "$TITLE" '[.projects[] | select(.title == $t)][0].number // empty')"
created=false
if [ -z "$number" ]; then
  number="$(gh project create --owner "$OWNER" --title "$TITLE" --format json | jq -r .number)"
  created=true
fi
project="$(gh project view "$number" --owner "$OWNER" --format json | jq -r .id)"
gh project link "$number" --owner "$OWNER" --repo "$REPO" >/dev/null
gh api -X PATCH "repos/$REPO" -F has_projects=true --silent

fields() { gh project field-list "$number" --owner "$OWNER" --limit 50 --format json; }
has_field() { fields | jq -e --arg n "$1" 'any(.fields[]; .name == $n)' >/dev/null; }

add_field() {
  # add_field <name> <dataType> [extra input as JSON]
  local extra="${3:-}"
  if has_field "$1"; then return 0; fi
  [ -n "$extra" ] || extra='{}'
  gql "$(jq -n --arg p "$project" --arg n "$1" --arg t "$2" --argjson x "$extra" '{
    query: "mutation($i: CreateProjectV2FieldInput!) { createProjectV2Field(input: $i) { clientMutationId } }",
    variables: { i: ({ projectId: $p, name: $n, dataType: $t } + $x) } }')" >/dev/null
  echo "    field: $1"
}

status="$(fields | jq -r '.fields[] | select(.name == "Status") | .id')"
# Replacing the options clears the status of existing items, so only do it for a fresh or default board.
if fields | jq -e '.fields[] | select(.name == "Status") | [.options[].name] == ["Todo", "In Progress", "Done"]' >/dev/null; then
  gql "$(jq -n --arg f "$status" '{
    query: "mutation($f: ID!, $o: [ProjectV2SingleSelectFieldOptionInput!]) { updateProjectV2Field(input: { fieldId: $f, singleSelectOptions: $o }) { clientMutationId } }",
    variables: { f: $f, o: [
      { name: "Backlog",   color: "GRAY",   description: "Erfasst, noch nicht eingeplant" },
      { name: "Sprint",    color: "BLUE",   description: "Für den laufenden Sprint ausgewählt" },
      { name: "In Arbeit", color: "YELLOW", description: "Wird gerade umgesetzt" },
      { name: "Review",    color: "PURPLE", description: "Pull Request offen oder fachliche Prüfung" },
      { name: "Fertig",    color: "GREEN",  description: "Gemergt, veröffentlicht, Issue geschlossen" } ] } }')" >/dev/null
  echo "    status columns set"
fi

add_field "Priorität" SINGLE_SELECT '{"singleSelectOptions":[
  {"name":"Hoch","color":"RED","description":"Zuerst"},
  {"name":"Mittel","color":"ORANGE","description":"Danach"},
  {"name":"Niedrig","color":"GRAY","description":"Wenn Zeit ist"}]}'
add_field "Story Points" NUMBER

# First sprint starts on the next SPRINT_DAY (today counts).
add_field "Sprint" ITERATION "$(jq -cn --argjson day "$SPRINT_DAY" --argjson len "$SPRINT_DAYS" '
  (now | floor / 86400 | floor) as $today
  | (($today + 3) % 7 + 1) as $weekday
  | ($today + (($day - $weekday + 7) % 7)) as $first
  | [range(0; 6) | { title: "Sprint \(. + 1)", duration: $len, startDate: (($first + . * $len) * 86400 | strftime("%Y-%m-%d")) }] as $it
  | { iterationConfiguration: { startDate: $it[0].startDate, duration: $len, iterations: $it } }')"

step "Views"
views="$(gql "$(jq -n --arg p "$project" '{ query: "query($p: ID!) { node(id: $p) { ... on ProjectV2 { views(first: 20) { nodes { id name } } } } }", variables: { p: $p } }')")"
default_view="$(jq -r '.data.node.views.nodes[] | select(.name == "View 1") | .id' <<<"$views")"
if [ -n "$default_view" ]; then
  gql "$(jq -n --arg v "$default_view" '{ query: "mutation($v: ID!) { updateProjectV2View(input: { viewId: $v, name: \"Backlog\" }) { clientMutationId } }", variables: { v: $v } }')" >/dev/null
fi
login_path="users/$OWNER"
[ "$(gh api "users/$OWNER" -q .type)" = "Organization" ] && login_path="orgs/$OWNER"
add_view() {
  # add_view <name> [filter]
  if jq -e --arg n "$1" 'any(.data.node.views.nodes[]; .name == $n)' <<<"$views" >/dev/null; then return 0; fi
  gh api -X POST "$login_path/projectsV2/$number/views" -f name="$1" -f layout=board ${2:+-f filter="$2"} --silent
  echo "    view: $1"
}
add_view "Board"
add_view "Aktueller Sprint" "sprint:@current"

if [ "$created" = true ]; then
  gql "$(jq -n --arg p "$project" --arg r "Backlog sind die Issues aus $REPO.

- Sprint: $((SPRINT_DAYS / 7)) Wochen. Aus dem Backlog auswählen, Feld \"Sprint\" setzen, Status \"Sprint\".
- Status: Backlog → Sprint → In Arbeit → Review → Fertig
- Priorität: Hoch, Mittel, Niedrig. Aufwand in Story Points (1, 2, 3, 5, 8).
- Fertig heißt: gemergt, Prüfungen grün, Doku aktuell, Issue geschlossen." '{
    query: "mutation($p: ID!, $r: String!) { updateProjectV2(input: { projectId: $p, readme: $r }) { clientMutationId } }",
    variables: { p: $p, r: $r } }')" >/dev/null
fi

step "Open issues → Backlog"
present="$(gh project item-list "$number" --owner "$OWNER" --limit 1000 --format json | jq -r '.items[].content.url // empty')"
status_json="$(fields | jq -c '.fields[] | select(.name == "Status")')"
backlog="$(jq -r '.options[] | select(.name == "Backlog") | .id' <<<"$status_json")"
for url in $(gh issue list -R "$REPO" --state open --limit 1000 --json url -q '.[].url'); do
  grep -qxF "$url" <<<"$present" && continue
  item="$(gh project item-add "$number" --owner "$OWNER" --url "$url" --format json | jq -r .id)"
  if [ -n "$backlog" ]; then
    gh project item-edit --id "$item" --project-id "$project" --field-id "$status" --single-select-option-id "$backlog" >/dev/null
  fi
  echo "    $url"
done

printf '\nDone: https://github.com/%s/projects/%s\n' "$login_path" "$number"
echo "Manual (no API): project → Workflows → \"Auto-add to project\" and \"Item closed → Fertig\"."
