# given a urlname, container name, and a port
# this script will 
#   ensure urlname is unique
#   create a new .conf file with the route block
#     .conf file will be named the {urlname}.conf
#   then the .json needs to be updated with the details about the new container
# reload nginx container to add new route

# this script is called, and is given name, container_name, port
# 1: ensure urlname uniqness with unique_url()
# 2: create a new .conf file with add_route()
# 3: update the .json file with update_json()
# 4: reload nginx container with reload_nginx()
# 5: emove_route method is needed for when containers get killed

import os
import json
import subprocess
import sys
from typing import Any
from datetime import datetime, timezone

BASE_DIR = os.path.dirname(__file__)                                                                                                                                                                                
NGINX_DIR = os.path.join(BASE_DIR, "../nginx/conf/codespaces")                                                                                                                                                      
JSON_FILE = os.path.join(BASE_DIR, "../data/routes.json")

def load_routes() -> dict[str, Any]:
    if not os.path.exists(JSON_FILE):
        return {}
    
    try:
        with open(JSON_FILE, "r") as f:
            return json.load(f)
    except json.JSONDecodeError:
        return {}

def add_route(urlname: str):
    # creates a .conf file with the route block
    # location /dev/urlname/ {
    #     proxy_pass http://container_name:port;
    #     proxy_set_header Host $host;
    # }

    # create a filename for the .conf file (just use the urlname, it is unique now)
    filename = f"{urlname}.conf"

    # store path to nginx files
    path = os.path.join(NGINX_DIR, filename)
    
    # contents of .conf file
    conf = f"""
location /dev/{urlname}/ {{
    proxy_pass http://{urlname}:3000/;
    proxy_set_header Host $host;
    proxy_http_version 1.1;                                                                                                                                                                                             
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection "upgrade";   
    access_log /var/log/nginx/access_logs/{urlname}.log;
}}
"""

    # write the file
    with open(path, "w") as f:
        f.write(conf.strip() + "\n")

def update_json(urlname: str):
    # updates the json with container information
    
    # get the container data
    routes = load_routes()

    # get date
    now = datetime.now(timezone.utc).isoformat()
    last_access = None

    # add the new object
    routes[urlname] = {
        "created": now, 
        "last_access": last_access 
    }

    # write to the file itself
    with open(JSON_FILE, "w") as f:
        json.dump(routes, f, indent=2)

def remove_route(urlname: str):
    # remove the container from the .json, and its corresponding .conf
    
    # get json data
    routes = load_routes()

    # remove this container
    routes.pop(urlname, None)
    
    # rewrite file
    with open(JSON_FILE, "w") as f:
        json.dump(routes, f, indent=2)
    
    # now search for and delete .conf file
    filename = f"{urlname}.conf"
    path = os.path.join(NGINX_DIR, filename)

    if os.path.exists(path):
        os.remove(path)

def reload_nginx():
    # reload the nginx container
    subprocess.run([
        "docker", "exec", "webserver",
        "nginx", "-s", "reload"
    ])



def main():
    urlname = sys.argv[1]

    add_route(urlname)
    update_json(urlname)
    reload_nginx()

if __name__ == "__main__":
    main()

