import json, os, re
from collections import defaultdict

def load_rows(path):
    rows = []
    with open(path) as f:
        for line in f:
            line = line.strip()
            if line:
                rows.append(json.loads(line))
    return rows

def group_by(rows, key):
    out = defaultdict(list)
    for r in rows:
        out[r.get(key)].append(r)
    return dict(out)

def summarize(groups):
    return {k: {"count": len(v), "ids": [r.get("id") for r in v]} for k, v in groups.items()}

def slugify(text):
    text = re.sub(r"[^a-zA-Z0-9]+", "-", text.lower())
    return text.strip("-")

def write_report(summary, path):
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    with open(path, "w") as f:
        for k, v in sorted(summary.items(), key=lambda kv: str(kv[0])):
            f.write(f"{slugify(str(k))}: {v['count']}\n")

if __name__ == "__main__":
    rows = load_rows("data.jsonl")
    write_report(summarize(group_by(rows, "kind")), "out/report.txt")
