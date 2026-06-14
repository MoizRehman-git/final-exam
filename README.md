# DevOps Final Lab

This project is a simple static HTML web application containerized with Docker and served by Nginx. It also includes an Azure DevOps YAML pipeline that checks out the source code and builds the Docker image.

## Project Structure

```text
devops-final-lab/
├── index.html
├── Dockerfile
├── azure-pipelines.yml
└── README.md
```

## Files Included

- `index.html`: Static web application page.
- `Dockerfile`: Builds an Nginx-based Docker image for the HTML app.
- `azure-pipelines.yml`: Azure DevOps pipeline for source checkout and Docker image build.
- `README.md`: Setup, Docker commands, Azure DevOps instructions, expected outputs, and screenshot checklist.

## Local Setup Instructions

### Prerequisites

Install the following tools:

- Docker Desktop
- Git
- A GitHub account
- An Azure DevOps account

Verify Docker and Git are installed:

```bash
docker --version
git --version
```

## Docker Commands

Run all commands from inside the `devops-final-lab` project folder.

### 1. Build the Docker Image

```bash
docker build -t devops-lab-image .
```

Expected output:

```text
Successfully built <image-id>
Successfully tagged devops-lab-image:latest
```

### 2. Run the Docker Container on Port 8080

```bash
docker run -d --name devops-lab-container -p 8080:80 devops-lab-image
```

Expected output:

```text
<container-id>
```

### 3. Verify the Container in Browser

Open this URL:

```text
http://localhost:8080
```

Expected result:

The browser displays the `DevOps Final Lab` web page with the message `Application running successfully`.

### 4. Verify the Container from Command Line

```bash
docker ps
```

Expected output should include:

```text
devops-lab-container
0.0.0.0:8080->80/tcp
```

You can also test the web page with:

```bash
curl http://localhost:8080
```

Expected output should include:

```html
<title>DevOps Final Lab</title>
```

### 5. List Running Containers

```bash
docker ps
```

### 6. List Docker Images

```bash
docker images
```

Expected output should include:

```text
devops-lab-image
```

### 7. Stop and Remove the Container

Use this when you are finished testing:

```bash
docker stop devops-lab-container
docker rm devops-lab-container
```

## Docker Troubleshooting

### Issue: Container Exits Immediately

Check all containers:

```bash
docker ps -a
```

View logs:

```bash
docker logs devops-lab-container
```

Common causes:

- The Dockerfile command is incorrect.
- Nginx was started in the background instead of the foreground.
- The image was not built correctly.

Fix used in this project:

```dockerfile
CMD ["nginx", "-g", "daemon off;"]
```

This keeps Nginx running in the foreground so the container stays alive.

### Issue: `localhost:8080` Not Opening

Check whether the container is running:

```bash
docker ps
```

Check logs:

```bash
docker logs devops-lab-container
```

Confirm the correct URL:

```text
http://localhost:8080
```

If the container is not running, start it again:

```bash
docker run -d --name devops-lab-container -p 8080:80 devops-lab-image
```

### Issue: Port Mapping Problems

Correct port mapping:

```bash
docker run -d --name devops-lab-container -p 8080:80 devops-lab-image
```

Explanation:

- `8080` is the port on your computer.
- `80` is the port inside the container where Nginx listens.
- The format is `HOST_PORT:CONTAINER_PORT`.

If port `8080` is already in use, run the container on another host port:

```bash
docker run -d --name devops-lab-container -p 8081:80 devops-lab-image
```

Then open:

```text
http://localhost:8081
```

If a container with the same name already exists, remove it:

```bash
docker rm -f devops-lab-container
```

## Azure DevOps Pipeline

The pipeline file is `azure-pipelines.yml`.

```yaml
trigger:
  branches:
    include:
      - main

pool:
  vmImage: ubuntu-latest

variables:
  imageName: devops-lab-image

steps:
  - checkout: self
    displayName: Checkout source code

  - script: |
      docker build -t $(imageName):$(Build.BuildId) .
      docker images
    displayName: Build Docker image
```

## Explanation of Every Pipeline Section

### `trigger`

```yaml
trigger:
  branches:
    include:
      - main
```

This tells Azure DevOps to automatically run the pipeline when code is pushed to the `main` branch.

### `pool`

```yaml
pool:
  vmImage: ubuntu-latest
```

This tells Azure DevOps to run the pipeline on a Microsoft-hosted Ubuntu build agent.

### `variables`

```yaml
variables:
  imageName: devops-lab-image
```

This defines a reusable variable named `imageName`. The pipeline uses it when building the Docker image.

### `steps`

```yaml
steps:
```

This section contains the tasks the pipeline will run.

### Source Code Checkout

```yaml
- checkout: self
  displayName: Checkout source code
```

This downloads the repository code into the Azure DevOps build agent so the pipeline can access the files.

### Docker Image Build

```yaml
- script: |
    docker build -t $(imageName):$(Build.BuildId) .
    docker images
  displayName: Build Docker image
```

This step builds the Docker image from the Dockerfile in the repository.

The image tag uses:

- `$(imageName)`: The custom image name, `devops-lab-image`.
- `$(Build.BuildId)`: The unique Azure DevOps build number.

Example generated image name:

```text
devops-lab-image:123
```

The `docker images` command lists images on the build agent so you can verify the image was created.

## Git Commands

Run these commands from inside the `devops-final-lab` folder.

### 1. Initialize Repository

```bash
git init
```

### 2. Add Files

```bash
git add .
```

### 3. Commit Code

```bash
git commit -m "Initial DevOps final lab project"
```

### 4. Rename Branch to Main

```bash
git branch -M main
```

### 5. Connect to GitHub Repository

Replace `YOUR_USERNAME` and `YOUR_REPOSITORY_NAME` with your GitHub details.

```bash
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPOSITORY_NAME.git
```

### 6. Push to GitHub

```bash
git push -u origin main
```

## Azure DevOps Setup Instructions

### 1. Create an Azure DevOps Project

1. Go to `https://dev.azure.com`.
2. Sign in with your Microsoft account.
3. Click `New project`.
4. Enter a project name, such as `DevOps Final Lab`.
5. Choose `Private` or `Public`.
6. Click `Create`.

### 2. Connect the GitHub Repository

1. Open your Azure DevOps project.
2. Go to `Pipelines`.
3. Click `Create Pipeline`.
4. Select `GitHub`.
5. Sign in to GitHub if prompted.
6. Authorize Azure Pipelines to access your GitHub repository.
7. Select the repository that contains this project.

### 3. Create the Pipeline

1. Choose `Existing Azure Pipelines YAML file`.
2. Select the branch `main`.
3. Select the path:

```text
/azure-pipelines.yml
```

4. Click `Continue`.
5. Review the pipeline YAML.
6. Click `Run`.

### 4. Run the Pipeline

After clicking `Run`, Azure DevOps starts a new pipeline build.

The pipeline performs:

- Source code checkout.
- Docker image build.
- Docker image listing for verification.

### 5. Verify Successful Build

In Azure DevOps:

1. Open `Pipelines`.
2. Select your pipeline.
3. Open the latest run.
4. Confirm the run status is successful.
5. Open the job logs.
6. Confirm the logs include the Docker build command.
7. Confirm the logs show the Docker image name.

Expected log output should include:

```text
docker build -t devops-lab-image:<build-id> .
devops-lab-image
```

## Screenshots to Take for Submission

Take the following screenshots for your assignment submission:

1. Project folder showing all files:

```text
index.html
Dockerfile
azure-pipelines.yml
README.md
```

2. Terminal showing Docker image build command:

```bash
docker build -t devops-lab-image .
```

3. Terminal showing successful Docker image build output.

4. Terminal showing the running container command:

```bash
docker run -d --name devops-lab-container -p 8080:80 devops-lab-image
```

5. Terminal showing running containers:

```bash
docker ps
```

The screenshot should show:

```text
0.0.0.0:8080->80/tcp
devops-lab-container
```

6. Browser showing the app running at:

```text
http://localhost:8080
```

7. Terminal showing Docker images:

```bash
docker images
```

The screenshot should show:

```text
devops-lab-image
```

8. GitHub repository page showing the uploaded project files.

9. Azure DevOps project page showing the created pipeline.

10. Azure DevOps pipeline run page showing a successful build.

11. Azure DevOps pipeline logs showing:

```text
Checkout source code
Build Docker image
docker build -t devops-lab-image:<build-id> .
```

## Final Expected Result

When the Docker container is running, visiting this URL:

```text
http://localhost:8080
```

should display the web application served from inside the Nginx Docker container.
