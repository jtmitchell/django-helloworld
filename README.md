# `helloworld` Demo Django Website

A sample django website for a presentation on using containers with Python development.

# Production Environment

Assume that the project has now been deployed into a cloud environment, and is running with
- A [Postgres](https://www.postgresql.org/) database
- A redis compatible [valkey](https://valkey.io/) cache

The project running as a container that we build in the GitHub workflow.

# Branch Status

The main branch has the final version of the containers and automation.

It supports
- the `docker-compose` development environment
- the `devcontainer` development environment
- the automation to create **git worktrees** and copy across the personal config files

# Developer Onboarding

**devcontainers**
- Checkout the code
- Build the devcontainer
  - either,  install the `devcontainer` CLI and build the container
  - or, start vscode, pycharm, zed, or any editor that supports devcontainers, and let it build the container
  - the default `.env` file is created wutomatically
- Start working inside the container
  - `devcontainer exec bash` to get a shell inside the container
  - or just use the compatible editor

**GitHub Codespaces**
- Start Codespaces from the repository
- After around 3 minutes you will be inside a vscode editor connected to the devcontainer

**docker compose**
- Checkout the code
- Install Python and dependancies
  - `just install`
- Create a `.env` file based on the sample
  - `cp sample-env.txt .env`
- Edit .env as required
- Start the docker compose services
  - `docker compose up`
  - http://localhost:8000/

Once you have an environment ready and can run some code, don't forget to create a database - the only environment that does this automatically is `docker compose`.
- `just migrate`

## External tools
- [git](https://git-scm.com/)
- [devcontainer](https://containers.dev/)
- Your preferred code editor
- [Docker](https://www.docker.com/) or [podman](https://podman.io/) to build and run containers

## Tools inside the devcontainer
- [uv](https://docs.astral.sh/uv/)
- [just](https://github.com/casey/just)
- Developer's preferred LLM agent harness
- postgres
- valkey


## Python managed dependancies

These are the major project dependancies, managed by `uv`.
- [Django](https://www.djangoproject.com/)
- [pre-commit](https://pre-commit.com/)
  - this brings in it's own dependancies, including [bandit](https://bandit.readthedocs.io/en/latest/)
- [pytest](https://docs.pytest.org/en/stable/)
- [ruff](https://docs.astral.sh/ruff/)
- [ty](https://docs.astral.sh/ty/)
- [granian](https://pypi.org/project/granian/2.2.1/)
- [redis](https://pypi.org/project/redis/)
- [psycopg2](https://pypi.org/project/psycopg2/)
- [whitenoise](https://pypi.org/project/whitenoise/)
- [tzdata](https://pypi.org/project/tzdata/)
