# CS 3030 — Final Capstone Project
Austin Moore | Hayden Swain-Schmit

Weber State University | Scripting Languages

---

# Cloudspacer

Simply put, our system creates ephemeral, containerized development environments
from user uploads and automatically manages their lifecycle.
It allows users to access a personal IDE on the web
Users upload a .zip file to our frontend, that .zip file is unzipped and mounted 
into a container running Theia, and nginx dynamically creates a route to that container.
After a period of inactivity, a webhook is sent warning about the containers impending deletion.
If the inactivity continues, the container and its associated project files are removed from the system.

## Architecture diagram

![alt text](image.png)

## Step-by-step setup and run instructions

1. Buy a domain through cloudflare
2. Setup certbot to get a https certificate
   a. Make sure to remove the 443 config and the separate server blocks before getting your certificates - Keep only the base server block with no 443 config
3. run ``cp env.example .env`` (fill in the environment variables)
4. Create a user file for dozzle ``docker run -it --rm amir20/dozzle generate admin --password <password> --email austinhuntermoore@gmail.com --name "Admin" `` > ./dozzle/users.yaml
5. ``docker compose up``

## How to run the tests

## Known limitations

One of the biggest limitations is that codespaces are not just accessible to who created them.
Currently, there is no authentication or authorization layer preventing anyone from accessing any codespace.
This means that containers are effectively public once they are created.
Along with user profiles, users should be able to track and delete their codespaces manually
The way inactivity is tracked may also be weak, as our logs just capture time of HTTP access.
This could potentially not reflect user activity inside the IDE (typing, idle tabs, etc)

Submitting a zip file with the same name as a previously submitted file will replace the old file. 
This was intended for a small environment where there would not be multiple projects with the same
name, this can be changed by configuring the unzip to allow multiple files just changing the postfix.

There is currently no way to delete codespaces from the webUI. Portainer was a prospective solution,
but that was a lot more setup then what time allowed for.


## Reflection paragraph

The system successfully automates creation and removal of containerized development environments, which is what our original goal was. In the future, or with more time, the next steps would be to add more usability to the front end (login/authorization, containers belong to users, etc).
This would require the implementation of some sort of database, we considered SQLite as a probable solution.
Also, names of zip files are not forced to be unique, so if a zip file of that name has already been uploaded, this would cause unknown behaviors



---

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
---


