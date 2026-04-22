import os
import sys
import docker
import logging

from docker.models.containers import Container

logger = logging.getLogger(__name__)

client = docker.from_env()

# Create codespace with a given project path
def create_codespace(project_path: str, name: str = None) -> Container:
    # When called via the Docker socket, volume paths must be host paths.
    # HOST_PROJECTS_DIR is injected by docker-compose so the daemon finds
    # the right directory on the host rather than inside this container.
    host_projects_dir = os.environ.get('HOST_PROJECTS_DIR')
    project_name = os.path.basename(project_path)
    if host_projects_dir:
        host_path = os.path.join(host_projects_dir, project_name)
    else:
        host_path = os.path.abspath(project_path)

    kwargs = {
        'detach': True,
        'network': 'theia-ide',
        'volumes': [f'{host_path}:/home/project']
    }
    if name:
        kwargs['name'] = name
    return client.containers.run(
        'ghcr.io/eclipse-theia/theia-ide/theia-ide:1.70.200',
        **kwargs
    )

"""
Calls the create codspace function and prints
the container name to stdout for the orchesrator
to use
"""
def main():
    if len(sys.argv) < 2:
        logger.error("No path to project provided")
        sys.exit(1)

    name = sys.argv[2] if len(sys.argv) >= 3 else None
    container = create_codespace(sys.argv[1], name)
    print(container.name)
    


if __name__ == '__main__':
    main()
