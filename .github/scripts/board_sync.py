"""Mirrors the Scrum labels of issues onto the repository's GitHub Project.

Labels: "status: backlog|sprint|in progress|review", "priority: high|medium|low", "sp: <n>", "sprint: <n>".
A closed issue is "Fertig". Usage: board_sync.py owner/repo [issue number]. Needs GH_TOKEN with repo + project.
"""
import json
import subprocess
import sys

STATUS = {"backlog": "Backlog", "sprint": "Sprint", "in progress": "In Arbeit", "review": "Review"}
PRIORITY = {"high": "Hoch", "medium": "Mittel", "low": "Niedrig"}


def gql(query, **variables):
    body = json.dumps({"query": query, "variables": variables})
    out = subprocess.run(["gh", "api", "graphql", "--input", "-"], input=body, capture_output=True, text=True)
    if out.returncode:
        sys.exit(out.stderr or out.stdout)
    return json.loads(out.stdout)["data"]


def main():
    owner, name = sys.argv[1].split("/")
    number = int(sys.argv[2]) if len(sys.argv) > 2 and sys.argv[2] else None
    repo = gql(
        """query($o:String!,$n:String!){repository(owner:$o,name:$n){projectsV2(first:5){nodes{id
        fields(first:30){nodes{... on ProjectV2Field{id name} ... on ProjectV2SingleSelectField{id name options{id name}}
        ... on ProjectV2IterationField{id name configuration{iterations{id title} completedIterations{id title}}}}}}}}}""",
        o=owner, n=name)["repository"]
    if not repo["projectsV2"]["nodes"]:
        sys.exit("No project is linked to this repository.")
    project = repo["projectsV2"]["nodes"][0]
    fields = {f["name"]: f for f in project["fields"]["nodes"] if f}
    issue_fields = "id number state labels(first:40){nodes{name}}"
    if number:
        issues = [gql("query($o:String!,$n:String!,$i:Int!){repository(owner:$o,name:$n){issue(number:$i){%s}}}" % issue_fields,
                        o=owner, n=name, i=number)["repository"]["issue"]]
    else:
        issues = gql("query($o:String!,$n:String!){repository(owner:$o,name:$n){issues(first:100,states:OPEN){nodes{%s}}}}" % issue_fields,
                        o=owner, n=name)["repository"]["issues"]["nodes"]
    for issue in issues:
        labels = [label["name"] for label in issue["labels"]["nodes"]]
        if "sprint-log" in labels:  # protocol issue of a sprint, not a backlog item
            continue
        values = dict(label.split(": ", 1) for label in labels if ": " in label)
        item = gql("mutation($p:ID!,$c:ID!){addProjectV2ItemById(input:{projectId:$p,contentId:$c}){item{id "
                    'fieldValueByName(name:"Status"){__typename}}}}', p=project["id"], c=issue["id"])["addProjectV2ItemById"]["item"]
        updates = {}
        status = "Fertig" if issue["state"] == "CLOSED" else STATUS.get(values.get("status", ""))
        if not status and not item["fieldValueByName"]:
            status = "Backlog"
        for field, wanted in (("Status", status), ("Priorität", PRIORITY.get(values.get("priority", "")))):
            option = next((o for o in fields.get(field, {}).get("options", []) if o["name"] == wanted), None)
            if option:
                updates[field] = {"singleSelectOptionId": option["id"]}
        if values.get("sp", "").isdigit() and "Story Points" in fields:
            updates["Story Points"] = {"number": int(values["sp"])}
        if "Sprint" in fields and values.get("sprint"):
            config = fields["Sprint"]["configuration"]
            match = next((i for i in config["iterations"] + config["completedIterations"]
                            if i["title"] == "Sprint " + values["sprint"]), None)
            if match:
                updates["Sprint"] = {"iterationId": match["id"]}
        for field, value in updates.items():
            gql("mutation($p:ID!,$i:ID!,$f:ID!,$v:ProjectV2FieldValue!){updateProjectV2ItemFieldValue(input:"
                "{projectId:$p,itemId:$i,fieldId:$f,value:$v}){clientMutationId}}",
                p=project["id"], i=item["id"], f=fields[field]["id"], v=value)
        print(f"#{issue['number']}: {', '.join(updates) or 'added'}")


if __name__ == "__main__":
    main()
