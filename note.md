# Docker - Complete Revision Notes

---

## Table of Contents

1. [What is Docker?](#1-what-is-docker)
2. [Why Docker? (Problems it Solves)](#2-why-docker-problems-it-solves)
3. [Docker Architecture](#3-docker-architecture)
4. [Docker vs Virtual Machines](#4-docker-vs-virtual-machines)
5. [Docker Installation](#5-docker-installation)
6. [Docker Images](#6-docker-images)
7. [Dockerfile - Deep Dive](#7-dockerfile---deep-dive)
8. [Dockerfile Instructions Reference](#8-dockerfile-instructions-reference)
9. [Multi-Stage Builds](#9-multi-stage-builds)
10. [Docker Containers](#10-docker-containers)
11. [Docker Networking](#11-docker-networking)
12. [Docker Volumes & Data Persistence](#12-docker-volumes--data-persistence)
13. [Docker Compose](#13-docker-compose)
14. [Docker Compose Commands](#14-docker-compose-commands)
15. [Environment Variables & Secrets](#15-environment-variables--secrets)
16. [.dockerignore](#16-dockerignore)
17. [Docker Layer Caching & Optimization](#17-docker-layer-caching--optimization)
18. [Security Best Practices](#18-security-best-practices)
19. [Docker Registry & Docker Hub](#19-docker-registry--docker-hub)
20. [Docker Logs & Debugging](#20-docker-logs--debugging)
21. [Docker in Production](#21-docker-in-production)
22. [Important Docker Commands Cheat Sheet](#22-important-docker-commands-cheat-sheet)
23. [Your Project Breakdown](#23-your-project-breakdown)

---

## 1. What is Docker?

Docker is a **containerization platform** that packages your application and all its dependencies together in the form of a **container**. This ensures your application works seamlessly in any environment (development, staging, production).

**Key Idea:** "It works on my machine" problem is solved. Docker ensures the same environment everywhere.

```
Your Code + Dependencies + Runtime + System Tools + Libraries = Docker Image
Docker Image + Running State = Docker Container
```

### Core Concepts

| Term           | Meaning                                                      |
| -------------- | ------------------------------------------------------------ |
| **Image**      | A blueprint/template (read-only) containing your app + dependencies |
| **Container**  | A running instance of an image (has its own filesystem, network, process space) |
| **Dockerfile** | A text file with instructions to build an image               |
| **Registry**   | A storage for Docker images (e.g., Docker Hub, AWS ECR, GCR)  |
| **Daemon**     | Background process that manages Docker objects                 |

---

## 2. Why Docker? (Problems it Solves)

| Problem                          | Docker Solution                              |
| -------------------------------- | -------------------------------------------- |
| "Works on my machine"            | Same image runs everywhere                   |
| Dependency conflicts             | Each container has isolated dependencies     |
| Slow onboarding for new devs     | `docker compose up` and everything runs      |
| Inconsistent environments        | Dev = Staging = Production                   |
| Resource waste with VMs          | Containers share OS kernel, lightweight      |
| Complex microservice deployment  | Each service = 1 container, compose manages all |

---

## 3. Docker Architecture

```
+--------------------------------------------------+
|                  Docker Client                    |
|          (docker CLI / Docker Desktop)            |
|    docker build, docker run, docker pull, etc.    |
+---------------------------+----------------------+
                            |  REST API
                            v
+--------------------------------------------------+
|                  Docker Daemon                    |
|                   (dockerd)                       |
|    Manages images, containers, networks, volumes  |
+--------+----------+----------+-------------------+
         |          |          |
    +----v---+ +----v---+ +---v-----+
    | Images | |Containers| |Networks|
    +--------+ +----------+ +--------+
         |
    +----v--------+
    |  Registry   |
    | (Docker Hub)|
    +-------------+
```

- **Docker Client:** What you type commands into (`docker build`, `docker run`)
- **Docker Daemon (dockerd):** The engine that does the actual work
- **Docker Registry:** Where images are stored (Docker Hub is default public registry)

### How `docker run` works internally:

1. Client sends request to Daemon
2. Daemon checks if image exists locally
3. If not, pulls from registry (Docker Hub)
4. Creates a container from the image
5. Allocates filesystem, network interface
6. Starts the container

---

## 4. Docker vs Virtual Machines

```
 Virtual Machine                    Docker Container
+-------------------+              +-------------------+
|      App A        |              |      App A        |
+-------------------+              +-------------------+
|   Bins/Libs       |              |   Bins/Libs       |
+-------------------+              +-------------------+
|   Guest OS        |              |                   |
|   (Full OS)       |              |  Docker Engine    |
+-------------------+              +-------------------+
|    Hypervisor     |              |     Host OS       |
+-------------------+              +-------------------+
|     Host OS       |              |    Hardware       |
+-------------------+              +-------------------+
|    Hardware       |
+-------------------+
```

| Feature          | Virtual Machine        | Docker Container       |
| ---------------- | ---------------------- | ---------------------- |
| Boot time        | Minutes                | Seconds                |
| Size             | GBs (full OS)          | MBs (only app + deps)  |
| Performance      | Slower (hypervisor)    | Near-native            |
| Isolation        | Complete (own OS)      | Process-level          |
| OS               | Each VM has full OS    | Shares host kernel     |
| Resource usage   | Heavy                  | Lightweight            |
| Portability      | Less portable          | Highly portable        |

---

## 5. Docker Installation

- **Windows/Mac:** Install Docker Desktop (includes Docker Engine + Docker CLI + Docker Compose)
- **Linux:** Install Docker Engine directly via package manager

```bash
# Verify installation
docker --version
docker compose version

# Test with hello-world
docker run hello-world
```

---

## 6. Docker Images

An image is a **read-only template** made of layers. Each instruction in Dockerfile creates a layer.

```
+---------------------------+
|  Layer 5: CMD node index  |  <-- Metadata layer
+---------------------------+
|  Layer 4: COPY . .        |  <-- Your application code
+---------------------------+
|  Layer 3: RUN npm install |  <-- Dependencies installed
+---------------------------+
|  Layer 2: WORKDIR /app    |  <-- Working directory set
+---------------------------+
|  Layer 1: node:20-alpine  |  <-- Base image (OS + Node.js)
+---------------------------+
```

### Image Commands

```bash
# List all images
docker images
docker image ls

# Pull an image from registry
docker image pull <image_name>:<tag>
docker image pull node:20-alpine3.19
docker image pull ubuntu:latest
docker image pull postgres:16

# Build an image from Dockerfile
docker build -t <name>:<tag> <context_path>
docker build -t my-app:1.0 .
docker build -t my-app:latest .

# Remove an image
docker image rm <image_name>
docker rmi <image_id>

# Remove all unused images
docker image prune
docker image prune -a    # Remove ALL unused images (not just dangling)

# Inspect an image (see layers, config, etc.)
docker image inspect <image_name>

# Tag an image (for pushing to registry)
docker tag my-app:1.0 username/my-app:1.0

# Push to Docker Hub
docker push username/my-app:1.0

# See image history (layers)
docker history <image_name>
```

### Image Naming Convention

```
registry/username/image_name:tag

Examples:
docker.io/library/node:20-alpine    (official image)
docker.io/myuser/my-app:v1.0        (user image)
node:20-alpine3.19                   (shorthand for official)
my-app:latest                        (local image)
```

### What is `alpine`?

Alpine Linux is a **minimal, security-focused Linux distribution** (~5MB). Using alpine-based images drastically reduces image size:

```
node:20          → ~1GB
node:20-slim     → ~200MB
node:20-alpine   → ~130MB
```

---

## 7. Dockerfile - Deep Dive

A Dockerfile is a set of instructions to build a Docker image.

### Your Root Dockerfile (Basic - JavaScript)

```dockerfile
# FROM: Sets the base image
# node:20.17.0-alpine3.19 means Node.js v20.17.0 on Alpine Linux 3.19
FROM node:20.17.0-alpine3.19

# WORKDIR: Sets the working directory inside the container
# All subsequent commands run from /app
WORKDIR /app

# COPY: Copies files from host to container
# First copy only package files (for better layer caching)
COPY package*.json .

# RUN: Executes commands during image BUILD time
RUN npm install

# Copy the rest of the application code
COPY index.js .

# EXPOSE: Documents which port the app uses (informational only)
EXPOSE 8000

# CMD: The command to run when container STARTS
CMD ["npm", "start"]
```

### Your ts-app Dockerfile (Advanced - Multi-Stage)

```dockerfile
# ============ Stage 1: Base ============
FROM node:20-alpine3.19 AS base
# AS base = naming this stage "base" for reference

# ============ Stage 2: Builder ============
FROM base AS builder
# Inherits from "base" stage

WORKDIR /app

# Copy dependency files first (caching optimization)
COPY package*.json .
COPY tsconfig.json .

# Install ALL dependencies (including devDependencies for TypeScript)
RUN npm install

# Copy source code
COPY src/ .

# Compile TypeScript to JavaScript
RUN npm run build
# This runs: tsc -p . (outputs to /app/dist/)

# ============ Stage 3: Runner (Production) ============
FROM base AS runner

WORKDIR /app

# Copy ONLY compiled output and package files from builder
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/package*.json .

# Install ONLY production dependencies (no devDependencies)
RUN npm install --omit=dev

# Create a non-root user for security
RUN addgroup nodejs
RUN adduser --ingroup nodejs --uid 1001 nodejs

# Switch to non-root user
USER nodejs

EXPOSE 8000

CMD ["npm", "start"]
```

**Why multi-stage?**
- Builder stage: has TypeScript, devDependencies, source code (~500MB+)
- Runner stage: has ONLY compiled JS + production deps (~150MB)
- Final image is much smaller and more secure

---

## 8. Dockerfile Instructions Reference

| Instruction    | Purpose                                          | Example                                    |
| -------------- | ------------------------------------------------ | ------------------------------------------ |
| `FROM`         | Base image to build upon                         | `FROM node:20-alpine`                      |
| `WORKDIR`      | Set working directory                            | `WORKDIR /app`                             |
| `COPY`         | Copy files from host to container                | `COPY package.json .`                      |
| `ADD`          | Like COPY but can extract tar & fetch URLs       | `ADD archive.tar.gz /app`                  |
| `RUN`          | Execute command during BUILD                     | `RUN npm install`                          |
| `CMD`          | Default command when container STARTS            | `CMD ["node", "index.js"]`                 |
| `ENTRYPOINT`   | Main executable (cannot be overridden easily)    | `ENTRYPOINT ["node"]`                      |
| `EXPOSE`       | Document port (does NOT publish it)              | `EXPOSE 8000`                              |
| `ENV`          | Set environment variable                         | `ENV NODE_ENV=production`                  |
| `ARG`          | Build-time variable                              | `ARG VERSION=1.0`                          |
| `USER`         | Switch to specified user                         | `USER nodejs`                              |
| `VOLUME`       | Create mount point for external storage          | `VOLUME /data`                             |
| `LABEL`        | Add metadata                                     | `LABEL version="1.0"`                      |
| `HEALTHCHECK`  | Define health check for container                | `HEALTHCHECK CMD curl -f http://localhost/` |
| `STOPSIGNAL`   | Set system call signal for stopping container    | `STOPSIGNAL SIGTERM`                       |

### CMD vs ENTRYPOINT

```dockerfile
# CMD - can be overridden when running container
CMD ["npm", "start"]
# docker run my-app             → runs "npm start"
# docker run my-app node app.js → runs "node app.js" (CMD overridden)

# ENTRYPOINT - always runs, CMD becomes arguments
ENTRYPOINT ["node"]
CMD ["index.js"]
# docker run my-app             → runs "node index.js"
# docker run my-app app.js      → runs "node app.js" (CMD overridden, ENTRYPOINT stays)
```

### Shell Form vs Exec Form

```dockerfile
# Exec form (preferred) - runs directly, no shell involved
CMD ["npm", "start"]
RUN ["npm", "install"]

# Shell form - runs via /bin/sh -c, allows variable expansion
CMD npm start
RUN npm install
```

---

## 9. Multi-Stage Builds

Multi-stage builds let you use multiple `FROM` statements. Each FROM starts a new stage. You can copy artifacts from one stage to another, leaving behind everything you don't need.

```
+-------------------+          +-------------------+
|   Builder Stage   |          |   Runner Stage    |
|                   |          |                   |
| - Source code     |  COPY    | - Compiled code   |
| - DevDependencies | -------> | - Prod deps only  |
| - Build tools     |  only    | - Minimal OS      |
| - TypeScript      |  dist/   |                   |
|                   |          |                   |
| Size: ~500MB      |          | Size: ~150MB      |
+-------------------+          +-------------------+
     (discarded)                  (final image)
```

### Benefits:

1. **Smaller images** - final image only has what's needed to run
2. **Security** - no build tools, source code, or dev dependencies in production
3. **Faster deployments** - smaller images push/pull faster
4. **Clean separation** - build logic separate from runtime

### Real-world pattern:

```dockerfile
# Stage 1: Install dependencies
FROM node:20-alpine AS deps
WORKDIR /app
COPY package*.json .
RUN npm ci

# Stage 2: Build
FROM deps AS builder
COPY . .
RUN npm run build

# Stage 3: Production
FROM node:20-alpine AS runner
WORKDIR /app
COPY --from=builder /app/dist ./dist
COPY --from=deps /app/node_modules ./node_modules
CMD ["node", "dist/index.js"]
```

---

## 10. Docker Containers

A container is a **running instance** of an image. It has its own:
- Filesystem (writable layer on top of image layers)
- Network interface
- Process namespace
- Can be started, stopped, restarted, deleted

### Container Lifecycle

```
docker create  →  Created
docker start   →  Running
docker pause   →  Paused
docker unpause →  Running
docker stop    →  Stopped (SIGTERM → SIGKILL after 10s)
docker kill    →  Stopped (immediate SIGKILL)
docker rm      →  Removed
```

### Container Commands

```bash
# Run a container (pull + create + start)
docker run <image>
docker run -d -p 8000:8000 --name my-container my-app:latest

# Flags explained:
# -d           → detached mode (run in background)
# -p 8000:8000 → port mapping (host:container)
# --name       → give container a name
# -it          → interactive + TTY (for shell access)
# --rm         → auto-remove container when it stops
# -e           → set environment variable
# -v           → mount volume
# --network    → connect to a network

# List running containers
docker ps
docker container ls

# List ALL containers (including stopped)
docker ps -a

# Stop a container (graceful - sends SIGTERM)
docker stop <container_name_or_id>

# Kill a container (forceful - sends SIGKILL)
docker kill <container_name_or_id>

# Remove a container
docker rm <container_name_or_id>

# Remove a running container forcefully
docker rm -f <container_name_or_id>

# Remove all stopped containers
docker container prune

# Enter a running container (interactive shell)
docker exec -it <container_name> /bin/sh
docker exec -it <container_name> bash

# Execute a command inside a running container
docker exec <container_name> ls /app

# View container logs
docker logs <container_name>
docker logs -f <container_name>    # follow (live stream)
docker logs --tail 100 <container_name>  # last 100 lines

# Inspect container details (IP, mounts, config, etc.)
docker inspect <container_name>

# See resource usage (CPU, memory)
docker stats
docker stats <container_name>

# Copy files between host and container
docker cp <container>:/path/file ./local/path
docker cp ./local/file <container>:/path/

# See container's port mappings
docker port <container_name>
```

### Important: Container is NOT a VM

A container is just an **isolated process** running on your host OS. It shares the host's kernel. When the main process (PID 1) inside a container exits, the container stops.

---

## 11. Docker Networking

Docker networking allows containers to communicate with each other and the outside world.

### Network Types (Drivers)

```
+--------------------------------------------------------------+
|                     Docker Network Drivers                    |
+--------------------------------------------------------------+
|                                                              |
|  1. bridge (default)  - Containers on same host communicate  |
|  2. host              - Container uses host's network        |
|  3. none              - No networking                        |
|  4. overlay           - Multi-host networking (Swarm)        |
|  5. macvlan           - Assign MAC address to container      |
+--------------------------------------------------------------+
```

### Bridge Network (Default)

```
Host Machine
+--------------------------------------------+
|                                            |
|  docker0 bridge (172.17.0.1)              |
|       |           |           |            |
|  +----+----+ +----+----+ +---+-----+      |
|  |Container| |Container| |Container|      |
|  |172.17.0.2| |172.17.0.3| |172.17.0.4|  |
|  +---------+ +---------+ +---------+      |
+--------------------------------------------+
```

- Default network for containers
- Containers can reach each other by IP address
- **Cannot** reach each other by container name (on default bridge)

### User-Defined Bridge Network

```bash
# Create a custom network
docker network create my-network

# Run containers on the same network
docker run -d --name backend --network my-network my-app
docker run -d --name db --network my-network postgres:16
```

- Containers **CAN** reach each other by container name (DNS resolution)
- This is what Docker Compose does automatically!
- Better isolation - only containers on same network can communicate

### Why Your ts-app Uses Service Names

In your `src/index.ts`:
```typescript
const redis = new Redis("redis://redis:6379");     // "redis" = service name
const client = new Client({ host: "db" });          // "db" = service name
```

Docker Compose creates a network and each service name becomes a DNS entry. So `redis` resolves to the Redis container's IP, and `db` resolves to the PostgreSQL container's IP.

### Network Commands

```bash
# List networks
docker network ls

# Create a network
docker network create <network_name>

# Inspect a network
docker network inspect <network_name>

# Connect a container to a network
docker network connect <network_name> <container_name>

# Disconnect
docker network disconnect <network_name> <container_name>

# Remove a network
docker network rm <network_name>

# Remove all unused networks
docker network prune
```

### Port Mapping

```bash
# -p host_port:container_port
docker run -p 8000:8000 my-app       # localhost:8000 → container:8000
docker run -p 3000:8000 my-app       # localhost:3000 → container:8000
docker run -p 127.0.0.1:8000:8000 my-app  # bind to specific interface

# EXPOSE in Dockerfile does NOT publish ports!
# You MUST use -p flag or docker-compose ports: to actually publish
```

---

## 12. Docker Volumes & Data Persistence

**Problem:** When a container is removed, all data inside it is lost. Volumes solve this.

```
Without Volume:                    With Volume:
+----------+                       +----------+
|Container |  docker rm            |Container |  docker rm
|  /data   |  ---------> GONE!    |  /data   |  ---------> Container gone
+----------+                       +----+-----+             but data safe!
                                        |
                                   +----v-----+
                                   | Volume   |
                                   | (on host)|
                                   +----------+
```

### Three Types of Mounts

```
1. Volumes (Docker-managed)      - Best for persistent data
2. Bind Mounts (host path)       - Best for development
3. tmpfs Mounts (memory only)    - Best for sensitive temp data
```

### Volumes (Recommended)

```bash
# Create a volume
docker volume create my-data

# Run with volume
docker run -v my-data:/var/lib/postgresql/data postgres:16

# List volumes
docker volume ls

# Inspect volume
docker volume inspect my-data

# Remove volume
docker volume rm my-data

# Remove all unused volumes
docker volume prune
```

### Bind Mounts (for Development)

```bash
# Mount current directory into container
docker run -v $(pwd):/app my-app

# Read-only bind mount
docker run -v $(pwd):/app:ro my-app
```

### Your docker-compose.yml Uses Named Volumes

```yaml
volumes:
  postgres_data:    # Named volume for PostgreSQL data
  redis_data:       # Named volume for Redis data

services:
  db:
    volumes:
      - postgres_data:/var/lib/postgresql/data   # Persist DB data
  redis:
    volumes:
      - redis_data:/data                          # Persist Redis data
```

This means: even if you `docker compose down`, your database data is preserved. Use `docker compose down -v` to also remove volumes (destructive!).

---

## 13. Docker Compose

Docker Compose is a tool for defining and running **multi-container** applications using a single YAML file.

### Why Docker Compose?

Without Compose (running 3 services manually):
```bash
docker network create my-net
docker run -d --name db --network my-net -e POSTGRES_PASSWORD=postgres postgres:16
docker run -d --name redis --network my-net redis:7-alpine
docker build -t backend .
docker run -d --name backend --network my-net -p 8000:8000 backend
```

With Compose (one command):
```bash
docker compose up
```

### Your docker-compose.yml Explained

```yaml
# docker-compose.yml

services:
  # Service 1: Your Node.js/TypeScript Backend
  backend:
    build:
      context: .              # Build context (Dockerfile location)
      dockerfile: Dockerfile  # Which Dockerfile to use
    ports:
      - "8000:8000"           # Map host:container port
    container_name: backend   # Custom container name
    depends_on:               # (you could add this)
      - db
      - redis

  # Service 2: PostgreSQL Database
  db:
    image: postgres:16        # Use official PostgreSQL 16 image
    container_name: postgres
    environment:
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
      POSTGRES_DB: postgres
    volumes:
      - postgres_data:/var/lib/postgresql/data  # Persist data

  # Service 3: Redis Cache
  redis:
    image: redis:7-alpine     # Use official Redis 7 on Alpine
    container_name: redis
    volumes:
      - redis_data:/data      # Persist data

# Named volumes declaration
volumes:
  postgres_data:              # Docker manages storage location
  redis_data:
```

### Docker Compose File Structure

```yaml
version: "3.8"        # (optional in modern Docker)

services:             # Define your containers
  service_name:
    image: ...        # Use an existing image
    build: ...        # OR build from Dockerfile
    ports: ...        # Port mapping
    environment: ...  # Environment variables
    volumes: ...      # Data persistence
    depends_on: ...   # Start order
    networks: ...     # Custom networks
    restart: ...      # Restart policy
    command: ...      # Override CMD
    healthcheck: ...  # Health monitoring

volumes:              # Named volumes
  volume_name:

networks:             # Custom networks
  network_name:
```

### Compose Key Options

```yaml
services:
  app:
    # Image or Build
    image: node:20-alpine              # Pull from registry
    build:
      context: ./app                   # Build context
      dockerfile: Dockerfile.prod      # Custom Dockerfile name
      args:
        NODE_ENV: production           # Build arguments

    # Ports
    ports:
      - "8000:8000"                    # host:container
      - "9229:9229"                    # debugger port

    # Environment Variables
    environment:
      - NODE_ENV=production
      - DB_HOST=db
    env_file:
      - .env                           # Load from file

    # Volumes
    volumes:
      - ./src:/app/src                 # Bind mount (development)
      - node_modules:/app/node_modules # Named volume

    # Restart Policy
    restart: always                    # always | unless-stopped | on-failure | no

    # Dependencies
    depends_on:
      db:
        condition: service_healthy     # Wait for health check
      redis:
        condition: service_started

    # Health Check
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8000/health"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 10s

    # Resource Limits
    deploy:
      resources:
        limits:
          cpus: "0.5"
          memory: 512M
```

---

## 14. Docker Compose Commands

```bash
# Start all services (build if needed)
docker compose up

# Start in detached (background) mode
docker compose up -d

# Build/rebuild images before starting
docker compose up --build

# Start specific service only
docker compose up backend

# Stop all services (containers stay)
docker compose stop

# Stop and remove containers + networks
docker compose down

# Stop, remove containers, AND delete volumes (DATA LOSS!)
docker compose down -v

# View running services
docker compose ps

# View logs
docker compose logs
docker compose logs -f              # Follow live
docker compose logs backend         # Specific service

# Execute command in a running service
docker compose exec backend sh
docker compose exec db psql -U postgres

# Run a one-off command
docker compose run backend npm test

# Rebuild a specific service
docker compose build backend

# Pull latest images
docker compose pull

# View service resource usage
docker compose top

# Scale a service (run multiple instances)
docker compose up --scale backend=3
```

---

## 15. Environment Variables & Secrets

### In Dockerfile

```dockerfile
# Set at build time
ARG NODE_ENV=production
ENV NODE_ENV=$NODE_ENV

# Set at runtime
ENV PORT=8000
ENV DB_HOST=localhost
```

### In docker-compose.yml

```yaml
services:
  app:
    environment:
      - NODE_ENV=production
      - DB_HOST=db
      - DB_PASSWORD=secret

    # OR load from file
    env_file:
      - .env
```

### .env file

```bash
# .env
NODE_ENV=production
DB_HOST=db
DB_USER=postgres
DB_PASSWORD=supersecret
PORT=8000
```

### Priority Order (highest to lowest)

1. Command line: `docker compose run -e VAR=value`
2. Shell environment variables
3. `.env` file
4. `environment:` in compose file
5. `ENV` in Dockerfile

### Docker Secrets (for sensitive data)

```yaml
# docker-compose.yml
services:
  db:
    secrets:
      - db_password

secrets:
  db_password:
    file: ./secrets/db_password.txt
```

---

## 16. .dockerignore

Just like `.gitignore`, this file tells Docker which files to **exclude** from the build context. This makes builds faster and images smaller.

```
# .dockerignore

node_modules
npm-debug.log
dist
.git
.gitignore
.env
.env.local
Dockerfile
docker-compose.yml
README.md
.vscode
*.md
.DS_Store
```

### Why it matters:

```
Without .dockerignore:
COPY . .  → copies node_modules, .git, etc. (100MB+)

With .dockerignore:
COPY . .  → copies only source code (few KB)
```

---

## 17. Docker Layer Caching & Optimization

Each Dockerfile instruction creates a **layer**. Docker caches layers and reuses them if nothing changed.

### How Caching Works

```dockerfile
FROM node:20-alpine          # Layer 1 (cached if same base)
WORKDIR /app                 # Layer 2 (cached)
COPY package*.json .         # Layer 3 (cached if package.json unchanged)
RUN npm install              # Layer 4 (cached if Layer 3 cached)
COPY . .                     # Layer 5 (INVALIDATED if any source file changed)
```

**Key Rule:** If a layer changes, ALL layers after it are rebuilt.

### Optimization Tips

```dockerfile
# BAD - npm install runs every time code changes
COPY . .
RUN npm install

# GOOD - npm install only runs when package.json changes
COPY package*.json .
RUN npm install
COPY . .
```

```dockerfile
# BAD - multiple RUN commands = multiple layers
RUN apt-get update
RUN apt-get install -y curl
RUN apt-get install -y git

# GOOD - combine into one layer
RUN apt-get update && \
    apt-get install -y curl git && \
    rm -rf /var/lib/apt/lists/*
```

### Image Size Optimization Checklist

1. Use **alpine** base images (`node:20-alpine` instead of `node:20`)
2. Use **multi-stage builds** (separate build from runtime)
3. Use **.dockerignore** to exclude unnecessary files
4. **Combine RUN** commands to reduce layers
5. **Clean up** in the same RUN (`rm -rf /var/cache/apk/*`)
6. Install only **production dependencies** (`npm install --omit=dev`)
7. Order Dockerfile instructions from **least to most frequently changing**

---

## 18. Security Best Practices

### 1. Don't Run as Root

```dockerfile
# Your ts-app does this correctly!
RUN addgroup nodejs
RUN adduser --ingroup nodejs --uid 1001 nodejs
USER nodejs
```

### 2. Use Specific Image Tags

```dockerfile
# BAD - "latest" can change unexpectedly
FROM node:latest

# GOOD - pinned version
FROM node:20.17.0-alpine3.19
```

### 3. Scan Images for Vulnerabilities

```bash
docker scout quickview my-app
docker scout cves my-app
```

### 4. Don't Store Secrets in Images

```dockerfile
# BAD
ENV DB_PASSWORD=mysecretpassword

# GOOD - pass at runtime
# docker run -e DB_PASSWORD=secret my-app
```

### 5. Use Multi-Stage Builds

Keep source code and build tools out of production images.

### 6. Use Read-Only Filesystem

```bash
docker run --read-only my-app
```

### 7. Set Resource Limits

```yaml
deploy:
  resources:
    limits:
      cpus: "1.0"
      memory: 512M
```

---

## 19. Docker Registry & Docker Hub

A registry stores Docker images. Docker Hub is the default public registry.

### Push to Docker Hub

```bash
# Login
docker login

# Tag your image
docker tag my-app:latest username/my-app:latest

# Push
docker push username/my-app:latest

# Pull (anyone can)
docker pull username/my-app:latest
```

### Other Registries

| Registry        | Provider     | URL                    |
| --------------- | ------------ | ---------------------- |
| Docker Hub      | Docker       | hub.docker.com         |
| ECR             | AWS          | aws.amazon.com/ecr     |
| GCR / Artifact  | Google Cloud | cloud.google.com       |
| ACR             | Azure        | azure.microsoft.com    |
| GHCR            | GitHub       | ghcr.io                |

---

## 20. Docker Logs & Debugging

```bash
# View logs
docker logs <container>
docker logs -f <container>           # Follow (stream)
docker logs --tail 50 <container>    # Last 50 lines
docker logs --since 2h <container>   # Last 2 hours

# Enter a running container
docker exec -it <container> /bin/sh
docker exec -it <container> bash

# See running processes
docker top <container>

# See real-time resource stats
docker stats

# Inspect everything about a container
docker inspect <container>

# See filesystem changes made by container
docker diff <container>

# Debug a failed container (run shell instead of CMD)
docker run -it --entrypoint /bin/sh my-app
```

### Common Debugging Scenarios

```bash
# Container exits immediately?
docker logs <container>              # Check for errors

# Can't connect to service?
docker inspect <container> | grep IPAddress
docker port <container>              # Check port mapping
docker network inspect bridge        # Check network

# Container running but app not working?
docker exec -it <container> sh       # Get inside
curl localhost:8000                   # Test from inside
```

---

## 21. Docker in Production

### Restart Policies

```yaml
services:
  app:
    restart: always          # Always restart (even on reboot)
    # restart: unless-stopped  # Restart unless manually stopped
    # restart: on-failure      # Restart only on failure
    # restart: "no"            # Never restart (default)
```

### Health Checks

```dockerfile
HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
  CMD curl -f http://localhost:8000/health || exit 1
```

Your root `index.js` already has a `/health` endpoint:
```javascript
app.get("/health", (req, res) => res.json({ message: "I am healthy" }));
```

### Docker in CI/CD Pipeline

```
Code Push → Build Image → Run Tests → Push to Registry → Deploy
                |              |              |              |
          docker build    docker run    docker push    docker pull
                          test suite    to ECR/GCR    on server
```

### Container Orchestration (Beyond Single Docker)

When you have many containers across many servers:

| Tool           | Use Case                              |
| -------------- | ------------------------------------- |
| Docker Compose | Single host, development/small deploy |
| Docker Swarm   | Multi-host, built into Docker         |
| Kubernetes     | Large-scale, industry standard        |

---

## 22. Important Docker Commands Cheat Sheet

### System Commands

```bash
docker version                 # Show Docker version
docker info                    # System-wide information
docker system df               # Show disk usage
docker system prune            # Remove ALL unused data
docker system prune -a         # Remove everything unused (aggressive)
```

### Image Commands

```bash
docker images                  # List images
docker build -t name:tag .     # Build image
docker pull image:tag          # Pull from registry
docker push image:tag          # Push to registry
docker rmi image               # Remove image
docker image prune -a          # Remove all unused images
docker history image           # Show image layers
docker save image > file.tar   # Export image to file
docker load < file.tar         # Import image from file
```

### Container Commands

```bash
docker run -d -p H:C --name N image   # Run container
docker ps                              # List running
docker ps -a                           # List all
docker stop container                  # Stop gracefully
docker start container                 # Start stopped
docker restart container               # Restart
docker rm container                    # Remove
docker rm -f container                 # Force remove
docker exec -it container sh           # Shell into
docker logs -f container               # Stream logs
docker inspect container               # Full details
docker cp container:/path ./path       # Copy files out
docker stats                           # Resource usage
```

### Volume Commands

```bash
docker volume create name      # Create volume
docker volume ls               # List volumes
docker volume inspect name     # Volume details
docker volume rm name          # Remove volume
docker volume prune            # Remove unused
```

### Network Commands

```bash
docker network create name     # Create network
docker network ls              # List networks
docker network inspect name    # Network details
docker network connect net container    # Connect
docker network disconnect net container # Disconnect
docker network rm name         # Remove network
docker network prune           # Remove unused
```

### Docker Compose Commands

```bash
docker compose up -d           # Start all (background)
docker compose up --build      # Rebuild & start
docker compose down            # Stop & remove
docker compose down -v         # Stop, remove & delete volumes
docker compose ps              # List services
docker compose logs -f         # Stream all logs
docker compose exec svc sh     # Shell into service
docker compose build           # Build images
docker compose pull            # Pull images
docker compose restart         # Restart services
```

---

## 23. Your Project Breakdown

### Project Structure

```
DOCKER/
├── Dockerfile              # Basic Node.js Dockerfile
├── index.js                # Simple Express server (JS)
├── package.json            # Dependencies (express)
├── package-lock.json
│
└── ts-app/                 # Advanced TypeScript project
    ├── Dockerfile          # Multi-stage build (current)
    ├── Dockerfile.old      # Single-stage build (previous)
    ├── docker-compose.yml  # Full stack: backend + postgres + redis
    ├── package.json        # TS deps (express, pg, ioredis)
    ├── tsconfig.json       # TypeScript configuration
    ├── src/
    │   ├── index.ts        # Entry point (connects to DB + Redis)
    │   └── app/
    │       └── server.ts   # Express app definition
    └── dist/               # Compiled JavaScript output
        ├── index.js
        └── app/
            └── server.js
```

### How Everything Connects

```
docker compose up
       |
       ├──→ Builds backend from Dockerfile (multi-stage)
       |         Stage 1: Install deps + compile TypeScript
       |         Stage 2: Copy dist/ + production deps only
       |
       ├──→ Pulls postgres:16
       |         Creates database with user/pass: postgres/postgres
       |         Data persisted in postgres_data volume
       |
       └──→ Pulls redis:7-alpine
                 Data persisted in redis_data volume

After startup:
  backend connects to "db" (postgres) on port 5432    ← DNS via Docker network
  backend connects to "redis" on port 6379             ← DNS via Docker network
  backend exposes port 8000 to host machine            ← port mapping
```

### Key Learnings from Your Project

1. **Layer Caching:** `COPY package*.json .` before `RUN npm install` - dependencies only reinstall when package.json changes
2. **Multi-Stage:** Builder has TypeScript + devDeps, Runner has only compiled JS + production deps
3. **Non-Root User:** `USER nodejs` - never run as root in production
4. **Service Discovery:** Container names (`db`, `redis`) become DNS names inside Docker network
5. **Named Volumes:** `postgres_data` and `redis_data` persist data across container restarts
6. **Alpine Images:** Using `alpine` variants for minimal image size

---

## Quick Revision Formulas

```
Image    = Dockerfile instructions executed = Read-only template
Container = Image + Writable layer + Running process
Volume   = Persistent storage outside container lifecycle
Network  = Communication channel between containers
Compose  = Multi-container orchestration from one YAML file

Build:   docker build -t name:tag .
Run:     docker run -d -p host:container --name n image
Enter:   docker exec -it container sh
Logs:    docker logs -f container
Clean:   docker system prune -a
Stack:   docker compose up -d --build
Teardown: docker compose down
```

---

*Notes prepared from project files in `c:\Users\harsh\OneDrive\Desktop\DOCKER`*
*Last updated: 2026-04-17*
