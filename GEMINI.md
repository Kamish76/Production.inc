
## Context & Architecture Routing (Graphify + Obsidian + ICM)
1. **Structural Discovery First:** Read `graphify-out/GRAPH_REPORT.md` before running broad file searches to locate God Nodes and module boundaries.
2. **Obsidian Memory (`devbrain`):** Read `01_Projects/Game1/Project-Context.md` and `02_Areas/Engineering-Standards/Stack-Overview.md`. Never search `04_Archives/` unless asked.
3. **ICM Staged Execution:** For multi-file features, follow `.icm/CONTEXT.md` (`01_spec` -> `02_plan` -> `03_verify`) and stop at `.icm/02_plan/output/plan.md` for user approval before editing code.

## Git Workflow (`main`-Only Solo Trunk)
- **Single Remote Branch:** `main` is the sole branch on `origin`. Never open PRs or push feature branches to `origin`.
- **Local Feature Branches:** Start each new chat, task, or plan on a local feature branch off `main` (`git checkout -b <type>/<short-slug>`).
- **Wrapup Auto-Merge (Keep Local Branch):** On `/wrapup`, switch to `main`, merge the feature branch with `git merge --no-ff <branch>`, **do not delete the local feature branch** (keep local branch pointers for history), and push `origin main`.

## Web Testing & Preview (Chrome)
- **Fixed Web Port (`8080`) with Persistent Chrome Profile:** Whenever launching Flutter on Web/Chrome for testing or UI/`impeccable` review, always use `flutter run -d web-server --web-port 8080` (or `./run_web.sh`) and open `http://localhost:8080` in your normal Google Chrome. Never use `flutter run -d chrome`, which launches an ephemeral temp profile that drops `localStorage` (`SharedPreferences`) on `Ctrl+C`, `q`, or `flutter clean`.
