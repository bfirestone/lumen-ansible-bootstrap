# 🚀 Ansible MicroK8s Bootstrap

This Ansible setup automates the installation steps from your `~/install.txt` file, specifically designed for bootstrapping MicroK8s instances on EC2.

## 🎯 What it installs:
- **Zsh** with Oh My Zsh configuration
- **MicroK8s** (Kubernetes) with configurable add-ons
- **Helm** package manager
- **kubectl** with automatic config setup
- **Essential development tools** (git, vim, htop, build-essential, etc.)
- **Helpful aliases and shortcuts**

## 📁 Project Structure:
```
ansible-bootstrap/
├── README.md
├── ansible.cfg                     # Ansible configuration
├── bootstrap-ec2.sh                # Legacy script (use bootstrap-microk8s.sh)
├── bootstrap-microk8s.sh           # ⭐ Main MicroK8s bootstrap script
├── inventories/
│   ├── localhost.yml               # For local testing
│   └── ec2.yml                     # MicroK8s-focused EC2 inventory
└── playbooks/
    ├── test-local.yml              # Simple test playbook
    ├── bootstrap-ec2.yml           # Generic bootstrap
    └── microk8s-bootstrap.yml      # ⭐ Main MicroK8s playbook
```

## 🚀 Quick Start:

### 1. Test locally (recommended first):
```bash
cd ~/ansible-bootstrap
./bootstrap-microk8s.sh --single-node -c -i inventories/localhost.yml  # Dry run
```

### 2. For EC2 instances:

**Step 1**: Edit `inventories/ec2.yml` with your EC2 details:
```yaml
all:
  children:
    microk8s_nodes:
      hosts:
        microk8s-master:
          ansible_host: 3.x.x.x              # Your EC2 public IP
          ansible_user: ubuntu                # or 'ec2-user' for Amazon Linux
          ansible_ssh_private_key_file: ~/.ssh/your-key.pem
          microk8s_role: master               # Optional: master/worker designation
      vars:
        enable_microk8s_addons: true          # Enable add-ons automatically
        microk8s_addons:                      # List of add-ons to enable
          - dns
          - storage
          - dashboard
          - ingress
```

**Step 2**: Bootstrap your instances:
```bash
# Single node setup (most common for testing)
./bootstrap-microk8s.sh --single-node -c    # Dry run first!
./bootstrap-microk8s.sh --single-node        # Actual execution

# Multi-node cluster setup
./bootstrap-microk8s.sh --multi-node -c      # Dry run first!
./bootstrap-microk8s.sh --multi-node         # Actual execution
```

## 🛠️ Script Options:
```bash
./bootstrap-microk8s.sh [OPTIONS]

Options:
  -h, --help                Show help message
  -c, --check              Dry run (no changes made)
  -d, --diff               Show what will change
  -l, --limit HOST         Run only on specific host
  --single-node            Single node setup (enables all add-ons)
  --multi-node             Multi-node setup (minimal add-ons)
```

## 🎯 What You Get After Bootstrap:

### Useful Aliases:
- `k` = `kubectl`
- `mk` = `microk8s` 
- `mkstatus` = `microk8s status`
- `kgp` = `kubectl get pods`
- `kgs` = `kubectl get services`
- `kgn` = `kubectl get nodes`

### Ready-to-Use Tools:
- **kubectl** configured and ready to use
- **Helm** for package management
- **zsh** with Oh My Zsh as default shell
- **microk8s-info.sh** script for comprehensive cluster status

### Environment Setup:
- User added to `microk8s` group
- kubectl config automatically generated
- Kubernetes completion enabled in zsh

## 🔧 Customization:

### Add More MicroK8s Add-ons:
Edit the `microk8s_addons` list in your inventory:
```yaml
microk8s_addons:
  - dns
  - storage
  - dashboard
  - ingress
  - registry
  - metrics-server
```

### Multi-Node Cluster:
Add multiple hosts to the `microk8s_nodes` group:
```yaml
microk8s_nodes:
  hosts:
    microk8s-master:
      ansible_host: 10.0.1.10
      microk8s_role: master
    microk8s-worker-1:
      ansible_host: 10.0.1.11
      microk8s_role: worker
    microk8s-worker-2:
      ansible_host: 10.0.1.12
      microk8s_role: worker
```

## 💡 Tips:
- **Always test with `-c` (check mode) first**
- **Use `--diff` to see exactly what will change**
- **Ensure SSH keys have proper permissions**: `chmod 600 ~/.ssh/your-key.pem`
- **After bootstrap, log out and back in for group changes**
- **Run `./microk8s-info.sh` on instances for full cluster status**

## 🆘 Troubleshooting:
- If MicroK8s isn't ready, wait a few minutes and check `microk8s status`
- For permission issues, ensure your user is in the `microk8s` group
- Use `microk8s inspect` for detailed troubleshooting

---

This setup replaces your manual `~/install.txt` workflow with automated, repeatable, and scalable infrastructure provisioning! 🎉

## 🔧 AWS CLI Integration

The playbook now includes AWS CLI v2 installation and configuration:

### ✅ **What's installed:**
- **AWS CLI v2** for ARM64 architecture
- **Pre-configured atolio-lab-2 profile** with SSO settings
- **Proper ~/.aws/config** setup

### 🚀 **Usage:**
```bash
# Login to AWS SSO
aws sso login --profile atolio-lab-2

# Use AWS commands with the profile
aws s3 ls --profile atolio-lab-2
aws ec2 describe-instances --profile atolio-lab-2

# Set as default profile (optional)
export AWS_PROFILE=atolio-lab-2
```

### 📋 **Profile Details:**
- **Account ID**: 336003673347
- **Role**: LabAdministratorAccess
- **Region**: us-west-2
- **SSO URL**: https://atolio.awsapps.com/start

### 💡 **Tips:**
- The microk8s-info.sh script now includes AWS CLI information
- AWS CLI is automatically configured during bootstrap
- Use `aws configure list-profiles` to see available profiles
