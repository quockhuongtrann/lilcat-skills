---
name: minigraphify
description: >
  Map a Python / JavaScript codebase and its docs into a local graph, then answer
  structure questions from it: who calls X, what does X depend on, how are A and B
  connected, which modules are hubs, are there import cycles, which docs describe
  this code. Fully offline, no LLM. Use when the user says "minigraphify", asks to
  map / visualize / graph a Python or JS repo, or asks a callers / dependencies /
  "how does this connect" question in a repo that has minigraphify-out/.
argument-hint: "[build [path] | query <name> | path <a> <b> | open]"
license: MIT
---

# minigraphify

`minigraphify` parses Python, JavaScript and Markdown / reST / text docs with
tree-sitter and writes a graph to `<project>/minigraphify-out/`. It is a CLI; this
skill drives it. Prefer it over grep for relationship questions (callers, imports,
inheritance, doc-to-code links): the graph already resolved them across files.

## 1. Make sure the CLI exists

```sh
minigraphify --help
```

If it is missing, install it once from GitHub (it is not on PyPI):

```sh
uv tool install git+https://github.com/quockhuongtrann/minigraphify
```

Upgrade to the latest `main` later with
`uv tool install --force git+https://github.com/quockhuongtrann/minigraphify`.

The repo is private, so git on the machine must be logged in to GitHub. If the
install fails with an authentication or "repository not found" error, tell the
user to run `gh auth login` (or `gh auth setup-git`) and retry; do not try other
sources. Do not install anything else.

## 2. Build (or refresh) the graph

```sh
minigraphify build <project-root>            # writes <project-root>/minigraphify-out/
minigraphify build . --ignore tests          # --ignore DIRNAME is repeatable
```

Rebuilding is cheap: unchanged files come from a content-hash cache. Rebuild
whenever code changed since the last build, instead of trusting a stale graph.
The build prints `N files (M from cache) -> nodes, edges, communities`; lines
starting `skipped` are files that failed to parse, so mention them if any appear.

Skipped automatically: `node_modules`, venvs, `dist`/`build`, caches,
dot-directories, `*.min.js`, and files that look like secrets.

## 3. Answer from the graph

Run these from the project root, or pass `--graph <root>/minigraphify-out/graph.json`.

| Question | Command |
|---|---|
| What is X, what does it call / import, who uses it | `minigraphify query X` |
| Two levels of neighbours | `minigraphify query X --depth 2` |
| How is A connected to B | `minigraphify path A B` |
| Overview: hubs, communities, import cycles | read `minigraphify-out/GRAPH_REPORT.md` |

Name matching, in order: exact node id, then exact qualname / label / file path,
then substring. Node ids look like `pkg/mod.py` (file), `pkg/mod.py::Class.method`
(symbol), and `docs/guide.md::Heading` (doc section).

Exit codes: **3** = ambiguous, the candidates are printed; rerun with the exact id
from that list (e.g. `pkg/entry.py::main`, not `main`). **4** = no match; try a
shorter name or check the build included that directory.

For questions the CLI does not cover (e.g. "every caller of X across the repo",
"all functions in community 4"), load `minigraphify-out/graph.json` with a short
Python script rather than reading source files:

```python
import json
g = json.load(open("minigraphify-out/graph.json", encoding="utf-8"))
callers = [e["source"] for e in g["edges"]
           if e["relation"] == "calls" and e["target"] == "pkg/mod.py::func"]
```

Schema: `nodes[]` have `id, label, qual, kind (file|class|function|method|section),
lang, file, line, community`; `edges[]` have `source, target, relation, confidence,
line`; `communities` maps id -> `{label, members}`.

## 4. Read edges honestly

| Relation | Meaning |
|---|---|
| `contains` | file -> class/function, class -> method, doc -> heading -> sub-heading |
| `imports` | file -> file |
| `calls` | function/method -> function/method/class (`new X()` included) |
| `inherits` | class -> base class |
| `references` | doc heading -> local file it links to |
| `mentions` | doc heading -> code named in backticks |

`confidence` is **EXTRACTED** (follows from an import, `self`/`this`, or the same
file) or **INFERRED** (a project-unique name). Say "probably" for INFERRED edges.
Calls into external libraries, dynamic dispatch and ambiguous names are *left
unlinked*, so "no callers in the graph" means "no statically resolvable callers",
not "dead code". Confirm with a source read before telling the user to delete anything.

## 5. Visualize

`minigraphify-out/graph.html` is a self-contained offline viewer (search, click
for neighbours, "Files only" toggle for big graphs). Open it for the user:

- Windows: `start "" minigraphify-out\graph.html`
- macOS: `open minigraphify-out/graph.html`
- Linux: `xdg-open minigraphify-out/graph.html`

## Argument shortcuts

- `/minigraphify` or `/minigraphify build [path]`: steps 1-2, then summarize the
  top of GRAPH_REPORT.md (counts, top 5 hubs, any import cycles).
- `/minigraphify query <name>` / `path <a> <b>`: step 3 with that command, then
  explain the result in plain words.
- `/minigraphify open`: build if `minigraphify-out/` is missing, then step 5.
