# plan is to store a .json of all the routes
# { 
#    "urlname(from the .zip file)": { 
#       "container": "abcdefg", 
#       "port": 3000, 
#       "created": "some date", 
#       "last_access": "some date" 
#    }
# }

# given a urlname, container name, and a port
# this script will 
#   ensure urlname is unique (look through all other .conf files)
#   create a new .conf file with the route block
#     .conf file will be named the {urlname}.conf
#   then the .json needs to be updated with the details about the new container
# reload nginx container to add new route

import os
import json
import subprocess
import sys
from typing import Any
from datetime import datetime, timezone

JSON_FILE = "../data/routes.json"
NGINX_DIR = "../nginx/conf/"

def load_routes() -> dict[str, Any]:
    if not os.path.exists(JSON_FILE):
        return {}
    
    try:
        with open(JSON_FILE, "r") as f:
            return json.load(f)
    except json.JSONDecodeError:
        return {}

def unique_url(urlname: str) -> str:
    # determines if the url is unique, alters it if not, and returns it
    routes = load_routes()

    # best case, url is already unique
    if urlname not in routes:
        return urlname
    
    # else, the name must already exist as a key
    # append a -1 to the end, and check again
    # if there is a -1 already, increment and try again
    # reasonably fail safe, but you could probably 
    # maliciously name a file and get this to break
    i = 1
    while True:
        newurl = f"{urlname}-{i}"
        if newurl not in routes:
            return newurl
        i += 1

def add_route(urlname: str, container_name: str, port: int):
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
    proxy_pass http://{container_name}:{port}/;
    proxy_set_header Host $host;
}}
"""

    # write the file
    with open(path, "w") as f:
        f.write(conf.strip() + "\n")

def update_json(urlname: str, container_name: str, port: int):
    # updates the json with container information
    
    # get the container data
    routes = load_routes()

    # get date
    now = datetime.now(timezone.utc).isoformat()
    last_access = None

    # add the new object
    routes[urlname] = {
        "container": container_name, 
        "port": port, 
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
    container = sys.argv[2]
    port = int(sys.argv[3])

    urlname = unique_url(urlname)

    add_route(urlname, container, port)
    update_json(urlname, container, port)
    reload_nginx()

if __name__ == "__main__":
    main()



# this script is called, and is given name, container_name, port
# 1: ensure urlname uniqness with unique_url()
# 2: create a new .conf file with add_route()
# 3: update the .json file with update_json()
# 4: reload nginx container with reload_nginx()
# 5: 

# a remove_route method is needed for later when containers get killed
