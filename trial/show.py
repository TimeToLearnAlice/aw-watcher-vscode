import json, sys, urllib.request
out = sys.argv[1]
buckets = json.load(open(f"{out}/buckets.json"))
for name in buckets:
    events = json.load(urllib.request.urlopen(f"http://localhost:5600/api/0/buckets/{name}/events?limit=-1"))
    json.dump(events, open(f"{out}/{name}.json", "w"), indent=1)
    print(f"== {name}: {len(events)} events")
    for e in reversed(events):
        d = e["data"]
        print(e["timestamp"][11:19], f"{e['duration']:7.1f} s", d.get("file", "").rsplit("/", 1)[-1], d.get("project"), d.get("branch"), d.get("language"), d.get("git_remote", ""))
    total = {}
    for e in events:
        k = e["data"].get("file", "").rsplit("/", 1)[-1]
        total[k] = total.get(k, 0) + e["duration"]
    print("sums:", {k: round(v) for k, v in total.items()})
if events:
    print(json.dumps(events[0]["data"], indent=1))
