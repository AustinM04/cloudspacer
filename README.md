# CS 3030 — Final Capstone Project

Weber State University | Scripting Languages

---

## Welcome

This is your starter repository for the CS 3030 Final Capstone Project. You
will design and build an original automation tool that integrates at least
**three** technology domains you have learned this semester: Bash scripting,
Python scripting, Docker, CI/CD pipelines, and logging/security practices.

The project has two graded parts:

| Part | What | Points | First step |
| --- | --- | --- | --- |
| **Part 1 — Proposal** | Define what you will build | 40 pts | Fill in `PROPOSAL.md` |
| **Part 2 — Implementation** | Build and demo it | 160 pts | Start after proposal is approved |

Read the full instructions for each part in the course project folder before
you begin.

---

## Team Setup

Teams of **exactly 2** are strongly encouraged. Solo students are allowed, but
the scope expectations are identical — no accommodation is made for working
alone.

**If you are working as a team:**

1. One team member accepts the GitHub Classroom assignment — this creates the
   shared repository.
2. The other team member accepts the **same** assignment link — GitHub Classroom
   will prompt them to join the existing team repo.
3. Both members should clone the repository and confirm they can push.
4. Both members must appear as commit authors in the Git history.

---

## Part 1: Proposal

**Due before you write any implementation code.**

1. Open `PROPOSAL.md` in this repository and edit it in place.
2. Fill in every section. Delete all instruction comments.
3. Commit and push your changes on a feature branch.
4. Open a pull request and merge it into `main`.
5. Submit the GitHub repository link on Canvas.

Your instructor will review the proposal and provide approval feedback on
Canvas. **Do not begin Part 2 until you receive approval.**

---

## Part 2: Implementation

**Begins after proposal approval and runs across a 10-day build window.**

Build the tool you proposed. As you work, maintain the Git workflow below.

### Git Workflow Requirements

| Requirement | Minimum |
| --- | --- |
| Feature branches | 5 with descriptive names |
| Merged pull requests | 3 (teams: ≥1 reviewed by partner) |
| Conventional commits | 15 (`feat:` `fix:` `docs:` `test:` `chore:`) |
| Commit cadence | Spread across the 10-day implementation window |
| Merge conflict resolved | 1, documented in PR or commit message |

Install the commit-msg hook now so conventional commits are enforced from
the start:

```bash
bash scripts/setup-hooks.sh
```

### What to Build

Your `src/` directory is empty — structure it however your tool requires.
Common layouts:

```text
./
├── Dockerfile
├── PROPOSAL.md
├── README.md
├── README_PROPOSAL.md
├── docker-compose.yml         
├── requirements.txt            # required dependencies
├── scripts
│   └── setup-hooks.sh          # included in assignment
├── src
│   ├── app.py                  # Flask app used to upload .zip files
│   ├── orchestrator.sh         # assignment included (template)
│   └── processor.py            # assignment included (template)
└── uploads                     # folder that would include any uploaded .zip files
├── docs
│   ├── final_rubric.md
│   └── proposal_rubric.md
```

Project can be run by following these steps:
Build image with:   docker compose up --build -d
Visit port 5000 to find the Flask app

Update this `README.md` as you build so it always reflects your current
project. By submission time it must include:

- What your tool does (2–3 sentences)
- Architecture diagram
- Step-by-step setup and run instructions
- How to run the tests
- Known limitations
- Reflection paragraph

### CI Workflow

A starter GitHub Actions workflow is in `.github/workflows/ci.yml`. Update
it as you add code — at minimum it must have two passing jobs on `main` by
submission time.

---

## Submission

When your project is complete:

1. Confirm all items in the submission checklist (see the full project
   instructions) are checked off.
2. Record your 8–12 minute video demo.
3. Submit on Canvas with:
   - The GitHub repository URL
   - The video link (YouTube/Vimeo/Loom — unlisted)

---

## Quick Reference

```bash
# Install git hooks (run once after cloning)
bash scripts/setup-hooks.sh

# Run Python tests with coverage
pytest src/ --cov=src --cov-report=term-missing

# Lint Bash files
shellcheck src/*.sh

# Lint Python files
pylint src/*.py
black --check src/

# Check CI workflow locally (optional, requires act)
act push
```
