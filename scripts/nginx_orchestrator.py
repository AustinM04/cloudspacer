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
import subprocess
import sys

BASE_DIR = os.path.dirname(__file__)                                                                                                                                                                                
NGINX_DIR = os.path.join(BASE_DIR, "../nginx/conf/codespaces")                                                                                                                                                      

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

def reload_nginx():
    # reload the nginx container
    subprocess.run([
        "docker", "exec", "webserver",
        "nginx", "-s", "reload",
        check=True
    ])



def main():
    urlname = sys.argv[1]

    add_route(urlname)
    reload_nginx()

if __name__ == "__main__":
    main()

