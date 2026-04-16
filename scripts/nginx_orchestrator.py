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


def unique_url(urlname: str) -> str:
    # determines if the url is unique, alters it if not, and returns it
    pass

def add_route(urlname: str, container_name: str, port: int):
    pass

def update_json(urlname: str, container_name: str, port: int):
    pass

def remove_route(urlname: str):
    pass

def reload_nginx():




# this script is called, and is given name, container_name, port
# 1: ensure urlname uniqness with unique_url()
# 2: create a new .conf file with add_route()
# 3: update the .json file with update_json()
# 4: reload nginx container with reload_nginx()
# 5: 

# a remove_route method is needed for later when containers get killed
