#!/bin/bash

# Quick script to bootstrap EC2 instances with Ansible

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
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
    echo "  -a, --addons             Enable MicroK8s add-ons"
    echo "  -l, --limit HOST         Limit execution to specific host"
    echo ""
    echo "Examples:"
    echo "  $0 -c                    # Dry run with default settings"
    echo "  $0 -d -a                 # Run with diff output and MicroK8s add-ons"
    echo "  $0 -l my-server -c       # Dry run on specific server only"
}

# Default values
INVENTORY="inventories/ec2.yml"
PLAYBOOK="playbooks/microk8s-bootstrap.yml"
CHECK_MODE=""
DIFF_MODE=""
ENABLE_ADDONS=""
LIMIT=""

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
        -a|--addons)
            ENABLE_ADDONS="-e enable_microk8s_addons=true"
            shift
            ;;
        -l|--limit)
            LIMIT="--limit $2"
            shift 2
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
    exit 1
fi

# Check if playbook file exists
if [[ ! -f "$PLAYBOOK" ]]; then
    echo -e "${RED}Error: Playbook file '$PLAYBOOK' not found${NC}"
    exit 1
fi

echo -e "${GREEN}Ansible EC2 Bootstrap${NC}"
echo "======================="
echo "Inventory: $INVENTORY"
echo "Playbook:  $PLAYBOOK"

if [[ -n "$CHECK_MODE" ]]; then
    echo -e "${YELLOW}Mode: DRY RUN${NC}"
fi

if [[ -n "$ENABLE_ADDONS" ]]; then
    echo "MicroK8s add-ons will be enabled"
fi

echo ""

# Build the ansible-playbook command
CMD="ansible-playbook -i $INVENTORY $PLAYBOOK $CHECK_MODE $DIFF_MODE $ENABLE_ADDONS $LIMIT"

echo "Running: $CMD"
echo ""

# Execute the command
$CMD
