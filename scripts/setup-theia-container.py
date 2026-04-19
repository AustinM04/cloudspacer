import os
import sys
import docker
import logging

from docker.models.containers import Container

logger = logging.getLogger(__name__)

client = docker.from_env()

# Create codespace with a given project path
def create_codespace(project_path: str) -> Container:
    abs_path = os.path.abspath(project_path)
    return client.containers.run(
        'ghcr.io/eclipse-theia/theia-ide/theia-ide:1.70.200',
        detach=True,
        network='theia-ide',
        volumes=[f'{abs_path}:/home/project']
    )

""" 
Calls the create codspace function and prints
the container name to stdout for the orchesrator
to use
"""
def main():
    if len(sys.argv) < 2:
        logger.error("No path to project provided")
        return 1
    
    container = create_codespace(sys.argv[1])
    print(container.name)
    


if __name__ == '__main__':
    main()
