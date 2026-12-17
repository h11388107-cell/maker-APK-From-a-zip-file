"""يطبع: النوع|مسار المشروع"""
import json, os, sys

SKIP = {"node_modules", ".git", "build", "dist", ".gradle", "__MACOSX"}

def kind(d, files):
    if "pubspec.yaml" in files:
        return "flutter"
    if "package.json" in files:
        try:
            p = json.load(open(os.path.join(d, "package.json"), encoding="utf-8-sig"))
            deps = {**p.get("dependencies", {}), **p.get("devDependencies", {})}
        except ValueError:
            deps = {}
        if "expo" in deps:
            return "expo"
        if "react-native" in deps:
            return "react-native"
        return "web"
    if files & {"settings.gradle", "settings.gradle.kts", "build.gradle", "build.gradle.kts"}:
        return "native"
    if "index.html" in files:
        return "html"

found = []
for d, subs, files in os.walk(sys.argv[1]):
    subs[:] = sorted(s for s in subs if s not in SKIP)
    k = kind(d, set(files))
    if k:
        depth = d.count(os.sep)
        found.append((k == "html", depth, d, k))
if found:
    _, _, d, k = min(found)
    print(f"{k}|{d}")
else:
    print("unknown|")
