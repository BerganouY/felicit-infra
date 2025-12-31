# Felicit Infra Project

This project contains the infrastructure and application code for a complete web application stack, deployed on AWS using Terraform, Ansible, and Docker.

## Security Warning

This project is configured with several insecure defaults that make it unsuitable for production use without modification. Please review the [Security Considerations](#security-considerations) section before deploying.

## Project Structure

- `terraform/`: Contains Terraform code to provision the underlying infrastructure on AWS.
- `ansible/`: Contains Ansible playbooks to configure the provisioned server.
- `app/felicit_app/`: A containerized Flask web application.
- `k8s/`: Contains Kubernetes manifests to deploy the application.

## Architecture Overview

The infrastructure is provisioned on AWS and consists of:

1.  **EC2 Instance**: A single `t3.small` instance running Ubuntu 22.04.
2.  **Security Group**: Configured to allow inbound traffic on ports `22` (SSH), `80` (HTTP), and `6443` (Kubernetes API).
3.  **SSH Key Pair**: A key pair is generated to allow secure access to the EC2 instance. The private key is stored at `ansible/private_key.pem`.

Once the infrastructure is provisioned, Ansible is used to configure the server with:

1.  **k3s**: A lightweight Kubernetes distribution.
2.  **Helm**: The Kubernetes package manager.
3.  **Vault**: Deployed via Helm for secrets management (in `dev` mode).
4.  **Prometheus/Grafana**: A monitoring stack deployed via Helm.

The application is a Python Flask "welcome book" that is containerized with Docker and deployed on the Kubernetes cluster. It uses a MariaDB database for persistence.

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
    This will create the EC2 instance, security group, and SSH key pair. **Note the public IP address of the server from the output.**

### 2. Configure the Server with Ansible

1.  Navigate to the `ansible/` directory.
2.  **Manual Step**: Update the `inventory.ini` file with the public IP address you obtained from the Terraform output. This is a known automation gap in the project.
3.  Run the Ansible playbook:
    ```bash
    ansible-playbook -i inventory.ini playbook.yml
    ```
    This will install and configure all the necessary software on the server.

### 3. Deploy the Application

The `k8s/` directory contains manifests to deploy the application.

**Note**: This project does not currently include a Kubernetes manifest for the MariaDB database. The application requires this database to function, so you will need to provision it separately.

To deploy the application, you would typically apply the manifests in the `k8s/` directory:
```bash
kubectl apply -f k8s/
```

### 4. Accessing the Services

-   **Application**: Once deployed and exposed via a service, the application will be accessible on port 80.
-   **Kubernetes API**: You can interact with the cluster using `kubectl` with the kubeconfig file from `/etc/rancher/k3s/k3s.yaml` on the server.
-   **Vault UI**: Accessible via a Kubernetes port-forward.
-   **Grafana**: Accessible via a Kubernetes port-forward.

## Security Considerations

-   **Open Ports**: The Terraform security group opens ports `22` (SSH) and `6443` (Kubernetes API) to the entire internet (`0.0.0.0/0`). This is a significant security risk and should be restricted to known IP addresses.
-   **Hardcoded Passwords**: The Flask application seeds the database with users that have weak, hardcoded passwords (e.g., `admin123`). These should be changed immediately.
-   **Vault in Dev Mode**: Vault is installed in `dev` mode, which is not persistent or secure for production use. All data will be lost on restart.
-   **Disabled Host Key Checking**: The Ansible playbook disables SSH host key checking, which makes the connection vulnerable to man-in-the-middle attacks. This should be enabled in a production environment.
