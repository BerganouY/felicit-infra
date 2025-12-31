# Felicit Infra Project

This project contains the infrastructure and application code for a complete web application stack, deployed on AWS using Terraform, Ansible, and Docker.

## Project Structure

- `terraform/`: Contains Terraform code to provision the underlying infrastructure on AWS.
- `ansible/`: Contains Ansible playbooks to configure the provisioned server, including installing a Kubernetes cluster and other services.
- `app/felicit_app/`: A containerized Flask web application.
- `k8s/`: (Currently empty) Intended for Kubernetes manifests to deploy the application.

## Architecture Overview

The infrastructure is provisioned on AWS and consists of the following:

1.  **EC2 Instance**: A single EC2 instance (t3.small) running Ubuntu 22.04 hosts the application stack.
2.  **Security Group**: A security group is configured to allow inbound traffic on the following ports:
    -   `22` (SSH)
    -   `80` (HTTP)
    -   `6443` (Kubernetes API)
3.  **SSH Key Pair**: An SSH key pair is generated to allow secure access to the EC2 instance. The private key is stored in `ansible/private_key.pem`.

Once the infrastructure is provisioned, Ansible is used to configure the server:

1.  **k3s**: A lightweight Kubernetes distribution is installed to orchestrate the application containers.
2.  **Helm**: The Kubernetes package manager is installed to simplify the deployment of third-party applications.
3.  **Vault**: HashiCorp Vault is installed via Helm for secrets management (in dev mode).
4.  **Prometheus/Grafana**: A monitoring stack is installed via Helm to provide observability into the cluster.

The application itself is a Python Flask web application that serves as a "welcome book". It is containerized using Docker and designed to be deployed on the Kubernetes cluster. The application uses a MariaDB database for persistence.

## Step-by-Step Deployment

### 1. Provision Infrastructure with Terraform

1.  Navigate to the `terraform/` directory.
2.  Initialize Terraform:
    ```bash
    terraform init
    ```
3.  Apply the Terraform configuration:
    ```bash
    terraform apply
    ```
    This will create the EC2 instance, security group, and SSH key pair. Note the public IP address of the server from the output.

### 2. Configure the Server with Ansible

1.  Navigate to the `ansible/` directory.
2.  Update the `inventory.ini` file with the public IP address of the server you obtained from the Terraform output.
3.  Run the Ansible playbook:
    ```bash
    ansible-playbook -i inventory.ini playbook.yml
    ```
    This will install and configure all the necessary software on the server.

### 3. Deploy the Application

The `k8s/` directory is currently empty, but would contain the Kubernetes manifests (`deployment.yaml`, `service.yaml`, etc.) to deploy the Flask application and its database to the k3s cluster.

### 4. Accessing the Services

-   **Application**: Once deployed, the application will be accessible via the server's public IP address on port 80.
-   **Kubernetes API**: You can interact with the Kubernetes cluster by using `kubectl` with the kubeconfig file located at `/etc/rancher/k3s/k3s.yaml` on the server.
-   **Vault UI**: The Vault UI will be accessible via a Kubernetes port-forward.
-   **Grafana**: The Grafana UI will also be accessible via a Kubernetes port-forward.
