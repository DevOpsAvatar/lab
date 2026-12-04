<picture><source media="(prefers-color-scheme: dark)" srcset="https://nextwork.ai/static/nextwork-logo-paper.svg" /><img src="https://nextwork.ai/static/nextwork-logo-leather.svg" alt="NextWork" width="300" /></picture>

# CI/CD Pipeline with GitHub Actions

**Project Link:** [View Project](https://nextwork.ai/projects/a172f332-08fb-40d7-8216-bef96e07e19d)

**Author:** Dennis Chigozirim

---

## Project Overview

### Goals and motivation

In this project, I'm building a fully automated CI/CD pipeline for a Node.js Express API that runs tests and delivers a Docker image on every push so that I can ensure my code is automatically tested and packaged into a ready-to-deploy container, making the shipping process faster and less error-prone.

## Architecture

![Animated architecture of the CI/CD pipeline: a push to GitHub triggers a GitHub Actions workflow whose test job checks out the code, sets up Node.js, installs dependencies and runs the Jest tests; if they pass, the build_and_push job logs in to Docker Hub, builds the multi-stage image with layer caching and pushes it with latest and commit-SHA tags](architecture.gif)

How the pipeline in `.github/workflows/ci.yml` works:

1. A push or pull request to `main` triggers the workflow.
2. The **test** job checks out the code, sets up Node.js 22 with the npm cache, runs `npm ci` and runs `npm test` (Jest and supertest).
3. The **build_and_push** job starts only if the tests pass (`needs: test`), and only on pushes, so pull requests are tested but never published.
4. It logs in to Docker Hub with a repository variable and secret, sets up Docker Buildx, builds the multi-stage image using the GitHub Actions layer cache, and pushes it to Docker Hub tagged `latest` and `sha-<commit>`.

If the tests fail, the pipeline stops and nothing is pushed.

> **Note:** GitHub only runs workflows from the `.github/workflows` folder at the root of a repository. The workflow file in this folder is kept for reference, and the pipeline ran from the original `hello-cicd` repository.

The editable source is [`architecture.drawio`](architecture.drawio). Open it in [draw.io](https://app.diagrams.net) to change it.

## Setting Up Docker Desktop and Docker Hub

### Environment setup

In this step, I'm setting up Docker Desktop, a Docker Hub account with a Personal Access Token, and my Node.js project folder with all its dependencies so that I can have the tools in place to package my app into a container that runs identically everywhere, and have the registry ready where my pipeline will push that container image.

![Setting Up Docker Desktop and Docker Hub](https://nextwork.ai/vibrant_orange_loyal_hoiho/uploads/a172f332-08fb-40d7-8216-bef96e07e19d_mkvlumwo)

## Building the Express API with Automated Tests

### API and test development

In this step, I'm building a simple Express API with two endpoints along with automated tests using Jest and supertest, so that my pipeline can have the foundation it needs to verify the code before building the container image.

![Building the Express API with Automated Tests](https://nextwork.ai/vibrant_orange_loyal_hoiho/uploads/a172f332-08fb-40d7-8216-bef96e07e19d_0d8nohq3)

### What the tests verify

The tests check that my API's `GET /` endpoint returns a welcome message and my `GET /health` endpoint returns a status of `ok`.

## Containerizing the Application with Docker

### Containerization approach

In this step, I'm containerizing my Express API using a Dockerfile and a .dockerignore file so that I can make my app portable and production-ready, bundling my code, runtime, and dependencies into a single image that runs identically anywhere.

![Containerizing the Application with Docker](https://nextwork.ai/vibrant_orange_loyal_hoiho/uploads/a172f332-08fb-40d7-8216-bef96e07e19d_gqav7dlo)

### Purpose of .dockerignore

The `.dockerignore` file excludes `node_modules` because `npm ci` installs fresh dependencies inside the container, and including my local copy would add bloat and potentially wrong platform binaries. `.git` and `.github` hold version control history and workflow files that the running app does not need, and `Dockerfile` and `.dockerignore` are build instructions, not application files.

## Defining the GitHub Actions Workflow

### Workflow design

In this step, I'm setting up a GitHub Actions workflow file that defines my CI/CD pipeline with a test job and a build-and-push job so that I can ensure my code is automatically tested, built, and pushed as a Docker image every time I push code.

![Defining the GitHub Actions Workflow](https://nextwork.ai/vibrant_orange_loyal_hoiho/uploads/a172f332-08fb-40d7-8216-bef96e07e19d_3u3btt92)

### Job dependency with needs

The `needs` keyword means that the `build_and_push` job will only run after the `test` job has completed successfully. If the tests fail, the pipeline will stop and the Docker image will not be built or pushed.

## CI/CD Pipeline Running End-to-End

### Triggering the pipeline

In this step, I'm pushing my code to a GitHub repository and configuring Docker Hub credentials as repository secrets so that the pipeline can execute automatically from start to finish, testing my code and delivering the Docker image.

![CI/CD Pipeline Running End-to-End](https://nextwork.ai/vibrant_orange_loyal_hoiho/uploads/a172f332-08fb-40d7-8216-bef96e07e19d_rbqhagt6)

### Automated pipeline behavior

When I push to `main`, the pipeline automatically runs the `test` job to install dependencies and run the Jest tests, and once those pass, the `build_and_push` job builds the Docker image and pushes it to Docker Hub.

## Optimizing with Docker Layer Caching and Multi-Stage Builds

![Optimizing with Docker Layer Caching and Multi-Stage Builds](https://nextwork.ai/vibrant_orange_loyal_hoiho/uploads/a172f332-08fb-40d7-8216-bef96e07e19d_id9u8qdv)

### Pipeline and image optimizations

In this project extension, I added a multi-stage Docker build, which helps because it creates a smaller production image by excluding development dependencies like Jest and supertest, and I added Docker layer caching (via GitHub Actions cache), which helps because it speeds up subsequent builds by reusing layers that haven't changed.

## Reflections and Takeaways

### Key tools and concepts

The key tools I used include Node.js, Express, Jest, supertest, Docker, GitHub Actions, and Docker Hub. Key concepts I learnt include how to write automated tests for an API, how to containerize an application using a multi-stage Dockerfile, and how to build an automated CI/CD pipeline that tests code and pushes container images automatically.

### Time and challenges

This project took me approximately 1 hour. The most challenging part was resolving the Git submodule issue with the workflow folder and debugging the YAML syntax and action versions in the GitHub Actions pipeline.

### Personal reflection

I did this project today to learn how to build an automated CI/CD pipeline that tests and packages a Node.js application into a Docker container. Another skill I want to learn is deploying this containerized application to a cloud provider like AWS, Azure, or Kubernetes.
