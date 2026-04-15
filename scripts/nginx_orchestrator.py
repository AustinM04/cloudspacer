# will update the dynamic.conf nginx file
# plan is to store a .json of all the routes
# name: 
# container: (name)
# port:

# {
#   "name-in-url": {
#     "container": "c_akjd782j",
#     "port": 3000
#   }
# }

# given a name, container name, and a port
# name will be seen in the URL, container name will be name of the container
# python will update the list of routes

# loop through the list of routes and for each one:
# generate a route block

# then rewrite the full file and reload


def add_route(name, container_name, port):
    pass

def load_routes(routes):
    pass

def save_routes(routes):
    pass

def remove_route(name):
    pass

def build_nginx_config():
    pass

def reload_nginx():




# this script is called, and is given name, container_name, port
# 1: update routes.json with add_route
# 2: loop through routes.json with load_routes()
# 3: for each route, create a route block with save_routes() (list of route blocks will be stored internally briefly)
# 4: then, wipe current dynamic.conf and replace with list of route blocks with build_nginx_conf()
# 5: then, reload nginx container with reload_nginx

# a remove_route method is needed for later when containers get killed
