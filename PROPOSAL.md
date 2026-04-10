# Final Capstone Proposal

**CS 3030 - Scripting Languages**
**Team Members:** Austin Moore (A#######) | Hayden Swain-Schmit (A#######)
**Date:** 2026-04-08

> **Instructions:** Fill in every section below. Delete all instruction
> comments (lines starting with `>`). Commit this file on a feature branch,
> open a PR, merge it into `main`, and submit the GitHub link on Canvas.
> Do not begin implementation until your instructor approves this proposal.
> This file is intentionally both the editable template and the final submitted
> proposal. Edit it directly.

---

## Section 1: Problem Statement

### What problem does your tool solve?
Automates the creation, access, and management of development containers because manually mounting projects, starting IDEs, exposing ports, and tracking container lifecycles is slow and error-prone. It also gives the developer the ability to access their codebase from anywhere, as long as they have a connection to the server.

### Who would use this tool and how?
Mostly, teams working on projects inside a company intranet would use this tool. The developer would upload their project folder through the web UI, the tool automatically creates a container with an IDE, and provides a URL to access it. The developer can code, test, and view logs without installing anything locally, while the system handles the container lifecycle, notifications (deletion warnings), and cleanup in the background.

### Why is automation the right solution here?
Automation is the right solution because setting up containers, mounting projects, launching IDEs, and tracking lifecycles manually is slow, repetitive, and error-prone. A script or pipeline ensures every container is created consistently, provides instant access through a URL, handles notifications, and automatically cleans up old environments.

---

## Section 2: Technical Design

### Core Components

| Component            | Technology       | Responsibility                                                             |
| -------------------- | ---------------- | -------------------------------------------------------------------------- |
| frontend UI          | Python (Flask)   | Allows user to upload project folder                                       |
| api_server.py        | Python (FastAPI) | Receives uploads and triggers container creation                           |
| docker_manager.py    | Python + Docker  | Creates new containers, mounts projects, starts IDE                        |
| webhook.sh           | Bash             | Sends Discord notifications when environment is about to be deleted        |
| scheduler.sh         | Bash + Cron      | Checks container TTL, sends warnings, archives, and deletes old containers |
| Theia                | Docker           | Provides IDE inside each container                                         |
| Dozzle               | Docker           | Shows live container logs                                                  |
| Portainer containers | Docker           | Allows user to manage running containers                                   |

### Technology Domains Used

- [x] Bash scripting (file operations, error handling, functions)
- [x] Python scripting (data processing, pytest, argparse)
- [x] Docker / container orchestration
- [ ] CI/CD pipelines / GitHub Actions
- [x] Logging, archiving, and security best practices

### Data Flow Diagram

```text
[User Uploads Project Folder via UI] 
	--> [FastAPI server receives upload] 
	--> [Python docker manager spins up container & mounts project] 
	--> [IDE URL returned to user]

[Cron (background)] 
	--> [Check TTL] 
	--> [Send webhooks] 
	--> [Archive / Delete container]
	
[Logs & Dashboard] 
	--> [Dozzle & Portainer display info]
```

### External Dependencies

<!-- List pip packages, Docker base images, GitHub APIs, or third-party services you plan to use. -->
Flask, FastAPI, Cron, Portainer, Dozzle, Ubuntu base image (?)

---

## Section 3: Scope and Feasibility

### Core Features (Must Have)

1. Upload a project folder via a web UI (Flask) and create a new container
2. Automatically launch a web-based IDE via Theia inside the container and provide a URL for access
3. Manage container lifecycle with TTL.
	1. send Discord notifications for warnings,
	2. archive projects
	3. delete containers automatically

### Stretch Features (Nice to Have)

1. Dashboard to manage multiple containers and projects visually.
2. User management
3. User based container management

### Scope Justification

This projects core functionalities rely on existing tools. Most of the project with be focused on setting up a simple web UI, orchestrating containers, and the TTL management. All of these can be completed in small, testable pieces.

### Known Risks and Mitigations

| Risk                             | Likelihood | Mitigation |
| -------------------------------- | ---------- | ---------- |
| Network/config issues with NGINX | Medium     |            |
|                                  |            |            |

---

## Section 4: Git and Collaboration Plan

### Repository

- https://github.com/CS3030-Valle-S26/project7-cooler-devops.git

### Planned Feature Branches

<!-- At least 4 branches. For teams, assign an owner to each. -->

| Branch Name              | Owner | Description |
| ------------------------ | ----- | ----------- |
| `feature/frontend-ui`    | Hayden | Flask Ui for adding folders that will be used for for code space |
| `feature/nxginx-server`  | Austin | Create configuration for nginx |
| `feature/compose-stack`  | Hayden | Create Docker compose stack for main docker containers |
| `feature/codespace-allocation`| Austin | Central logic for creating new docker container and nginx entry for the codespace |
| `feature/webhook-integration`| Austin | Integrate webhooks into codespace creation logic |
| `feature/cron-tasks`      | Hayden | Create cron tasks for detecting old codespaces and using the webhooks to send a message saying the codespace will be archived after 1 week, then messages for deletion at a day before 2 weeks and the day of then post deletion |

### Commit Conventions

We will follow conventional commit format: `feat:` `fix:` `docs:` `test:` `chore:` `refactor:`

Example: `feat(parser): add JSON log detection`

### Work Division (Teams Only)

We will divide the work by components and we will colaborate on larger features

---

## Section 5: Timeline and Milestones

<!-- Use relative day markers across a roughly 10-day project span after approval.
     Replace the sample milestones below with your own plan. -->

| Date | Milestone | Responsible |
| --- | --- | --- |
| [Day 1] | Proposal approved and implementation begins | Both |
| [Day 3] | Core Bash/Python components functional | [name] |
| [Day 5] | Docker and/or CI/CD components functional | [name] |
| [Day 7] | All core features complete, tests passing | Both |
| [Day 9] | Documentation complete and video recorded | Both |
| [Day 10] | Canvas submission completed | Both |

---

## Section 6: Testing Strategy

### How will you verify your tool works?

- **Unit tests (pytest):** [which functions/modules will you test?]
We do not plan to implement pytest as this will be on a distributed system and that would be difficult with the timeframe.
- **Integration tests:** [what end-to-end scenario will you run?]
We will try to implement a short script that will open a code space and check that webhooks get sent and that the docker container exists
- **Manual testing:** [what edge cases will you try by hand?]
We will manually walk through the process of creating a code space from adding the folder to getting each of the deletion webhooks sent and automatic deletions. We will shorten the deletion and archive times for this test.

### Definition of Done

<!-- Measurable and specific — how will you know when core features are complete? -->

Our project is complete when we can fully go through the process of uploading a project folder on the web UI and we press generate and it creates a codespace and gives us the url of the new codespace. Also all webhooks are working and cron jobs are functional and idempotent. 


---

## Instructor Approval

*Leave this section blank — your instructor will complete it.*

- [ ] Approved as submitted
- [ ] Approved with the following modifications:
- [ ] Needs revision:

**Instructor signature / date:** _______________