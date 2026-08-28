# Git Cheatsheet — my daily workflow

## Setup (once per machine)

```bash
git config --global user.name "Azhar"
git config --global user.email "322079160+AzharK07@users.noreply.github.com"   # privacy-friendly
git config --global init.defaultBranch main
git config --global pull.rebase true
```

## The daily loop

```bash
git status                  # what changed? (run this constantly)
git add file.txt            # stage one file
git add -p                  # stage hunk by hunk — review as you go
git commit -m "Add nginx config"
git log --oneline --graph --all    # see history beautifully
git diff                    # unstaged changes
git diff --staged           # staged changes (what the commit will contain)
```

## Remotes

```bash
git clone https://github.com/AzharK07/devops-hands-on.git
git remote -v
git push -u origin main     # -u links branch to remote (once)
git pull                    # fetch + merge
git fetch                   # just download, don't touch my branches
```

## Branching

```bash
git switch -c feature/monitoring    # create + move to new branch
git switch main                     # back to main
git merge feature/monitoring        # merge into current branch
git branch -d feature/monitoring    # delete merged branch
```

Flow for every task: `main` → `switch -c feature/x` → commit →
push branch → open Pull Request → review → merge → delete branch.

## Undo recipes (the ones that save lives)

| Situation | Command |
|-----------|---------|
| Broke something, not committed yet | `git restore file` |
| Staged something wrong | `git restore --staged file` |
| Bad commit, keep changes | `git commit --amend` |
| Bad commit on top, throw away | `git reset --hard HEAD~1` ⚠️ |
| Need to see an old version | `git checkout <sha> -- file` |
| Committed to the wrong branch | `git stash` → switch → `git stash pop` |
| Total disaster | `git reflog` — almost nothing is truly lost |

## Fixing mistakes on GitHub

```bash
git revert <sha>            # safe "anti-commit" — history stays clean for teams
```

## .gitignore essentials

```
.env                # secrets NEVER go in git
__pycache__/ *.class out/ node_modules/
tasks.json data/    # local runtime state
.venv/ .idea/ .vscode/
```

## Good commit messages (conventional style)

```
feat: add redis cache to visitor counter
fix: handle redis connection refused error
docs: explain compose networking in README
chore: bump flask to 3.0
```

## My rules to self

1. Commit small, commit often — big commits hide mistakes.
2. `git status` before EVERY destructive command.
3. Never force-push to a shared branch (`--force-with-lease` if I must).
4. Secrets stay out: check for `.env` before `git add .`.
