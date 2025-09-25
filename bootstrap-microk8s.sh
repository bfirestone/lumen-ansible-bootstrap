#!/bin/bash

# Script to bootstrap MicroK8s EC2 instances with Ansible

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -h, --help                Show this help message"
    echo "  -i, --inventory FILE      Inventory file (default: inventories/ec2.yml)"
    echo "  -p, --playbook FILE       Playbook file (default: playbooks/microk8s-bootstrap.yml)"
    echo "  -c, --check              Dry run (check mode)"
    echo "  -d, --diff               Show differences"
    echo "  -l, --limit HOST         Limit execution to specific host"
    echo "  --single-node            Setup for single node (enables addons by default)"
    echo "  --multi-node             Setup for multi-node cluster (minimal addons)"
    echo ""
    echo "Examples:"
    echo "  $0 -c                    # Dry run with default settings"
    echo "  $0 --single-node -d      # Single node setup with diff output"
    echo "  $0 -l microk8s-master    # Run only on master node"
    echo "  $0 --multi-node          # Multi-node cluster setup"
}

# Default values
INVENTORY="inventories/ec2.yml"
PLAYBOOK="playbooks/microk8s-bootstrap.yml"
CHECK_MODE=""
DIFF_MODE=""
LIMIT=""
EXTRA_VARS=""

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            usage
            exit 0
            ;;
        -i|--inventory)
            INVENTORY="$2"
            shift 2
            ;;
        -p|--playbook)
            PLAYBOOK="$2"
            shift 2
            ;;
        -c|--check)
            CHECK_MODE="--check"
            shift
            ;;
        -d|--diff)
            DIFF_MODE="--diff"
            shift
            ;;
        -l|--limit)
            LIMIT="--limit $2"
            shift 2
            ;;
        --single-node)
            EXTRA_VARS="-e enable_microk8s_addons=true -e kubectl_config_setup=true"
            shift
            ;;
        --multi-node)
            EXTRA_VARS="-e enable_microk8s_addons=false -e kubectl_config_setup=true"
            shift
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            usage
            exit 1
            ;;
    esac
done

# Check if inventory file exists
if [[ ! -f "$INVENTORY" ]]; then
    echo -e "${RED}Error: Inventory file '$INVENTORY' not found${NC}"
    echo "Please create and configure your inventory file first."
    echo ""
    echo "Example inventory structure:"
    echo -e "${YELLOW}microk8s_nodes:"
    echo "  hosts:"
    echo "    microk8s-master:"
    echo "      ansible_host: 3.x.x.x"
    echo "      ansible_user: ubuntu"
    echo "      ansible_ssh_private_key_file: ~/.ssh/your-key.pem${NC}"
    exit 1
fi

# Check if playbook file exists
if [[ ! -f "$PLAYBOOK" ]]; then
    echo -e "${RED}Error: Playbook file '$PLAYBOOK' not found${NC}"
    exit 1
fi

echo -e "${BLUE}🚀 Ansible MicroK8s Bootstrap${NC}"
echo "==============================="
echo "Inventory: $INVENTORY"
echo "Playbook:  $PLAYBOOK"

if [[ -n "$CHECK_MODE" ]]; then
    echo -e "${YELLOW}Mode: DRY RUN (no changes will be made)${NC}"
fi

if [[ -n "$EXTRA_VARS" ]]; then
    echo "Extra variables: $EXTRA_VARS"
fi

if [[ -n "$LIMIT" ]]; then
    echo "Limited to: ${LIMIT#--limit }"
fi

echo ""

# Build the ansible-playbook command
CMD="ansible-playbook -i $INVENTORY $PLAYBOOK $CHECK_MODE $DIFF_MODE $EXTRA_VARS $LIMIT"

echo "Running: $CMD"
echo ""

# Execute the command
$CMD

if [[ -z "$CHECK_MODE" ]]; then
    echo ""
    echo -e "${GREEN}✅ Bootstrap completed!${NC}"
    echo ""
    echo -e "${BLUE}Next steps:${NC}"
    echo "1. SSH to your instance(s)"
    echo "2. Run: source ~/.zshrc"
    echo "3. Test with: microk8s status"
    echo "4. Check cluster: kubectl get nodes"
    echo "5. Run: ./microk8s-info.sh for full status"
fi
