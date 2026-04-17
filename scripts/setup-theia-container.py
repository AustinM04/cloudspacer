import docker

client = docker.from_env()

def create_codespace(project_path, workspace_id):
    container = client.containers.run(
        'theia-ide/theia-ide:1.70.200',
        detach=True,
        network='theia-ide'
        # TODO: Find how to attach multiple codespaces to the same network on the same port
        # Will be expanded with more research
    )

# TODO: Add function to edit nginx config to add another route