#!/bin/bash

# OpenStack Lab VM Creation Script
# This script creates the necessary Multipass VMs for the OpenStack lab

set -e

# Configuration
CONTROLLER_VM_NAME="openstack-controller"
COMPUTE_VM_NAME="openstack-compute"
CONTROLLER_IP="192.168.1.10"
COMPUTE_IP="192.168.1.11"
CONTROLLER_MEMORY="4G"
COMPUTE_MEMORY="8G"
CONTROLLER_CPU="2"
COMPUTE_CPU="4"
DISK_SIZE="20G"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Multipass is installed
check_multipass() {
    if ! command -v multipass &> /dev/null; then
        print_error "Multipass is not installed. Please install it first."
        print_status "Installation instructions: https://multipass.run/docs/installing-on-macos"
        exit 1
    fi
}

# Check if VMs already exist
check_existing_vms() {
    if multipass list | grep -q "$CONTROLLER_VM_NAME"; then
        print_warning "Controller VM '$CONTROLLER_VM_NAME' already exists."
        read -p "Do you want to delete and recreate it? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            print_status "Deleting existing controller VM..."
            multipass delete "$CONTROLLER_VM_NAME" --purge
        else
            print_status "Skipping controller VM creation."
            CONTROLLER_EXISTS=true
        fi
    fi

    if multipass list | grep -q "$COMPUTE_VM_NAME"; then
        print_warning "Compute VM '$COMPUTE_VM_NAME' already exists."
        read -p "Do you want to delete and recreate it? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            print_status "Deleting existing compute VM..."
            multipass delete "$COMPUTE_VM_NAME" --purge
        else
            print_status "Skipping compute VM creation."
            COMPUTE_EXISTS=true
        fi
    fi
}

# Create controller VM
create_controller_vm() {
    if [ "$CONTROLLER_EXISTS" != true ]; then
        print_status "Creating controller VM: $CONTROLLER_VM_NAME"
        multipass launch 20.04 \
            --name "$CONTROLLER_VM_NAME" \
            --memory "$CONTROLLER_MEMORY" \
            --cpus "$CONTROLLER_CPU" \
            --disk "$DISK_SIZE" \
            --cloud-init cloud-init-controller.yaml

        print_status "Waiting for controller VM to be ready..."
        sleep 30

        # Configure static IP
        print_status "Configuring static IP for controller VM..."
        multipass exec "$CONTROLLER_VM_NAME" -- sudo bash -c "
            cat > /etc/netplan/01-netcfg.yaml << 'EOF'
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s3:
      dhcp4: false
      addresses:
        - $CONTROLLER_IP/24
      gateway4: 192.168.1.1
      nameservers:
        addresses: [8.8.8.8, 8.8.4.4]
EOF
            netplan apply
        "
    fi
}

# Create compute VM
create_compute_vm() {
    if [ "$COMPUTE_EXISTS" != true ]; then
        print_status "Creating compute VM: $COMPUTE_VM_NAME"
        multipass launch 20.04 \
            --name "$COMPUTE_VM_NAME" \
            --memory "$COMPUTE_MEMORY" \
            --cpus "$COMPUTE_CPU" \
            --disk "$DISK_SIZE" \
            --cloud-init cloud-init-compute.yaml

        print_status "Waiting for compute VM to be ready..."
        sleep 30

        # Configure static IP
        print_status "Configuring static IP for compute VM..."
        multipass exec "$COMPUTE_VM_NAME" -- sudo bash -c "
            cat > /etc/netplan/01-netcfg.yaml << 'EOF'
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s3:
      dhcp4: false
      addresses:
        - $COMPUTE_IP/24
      gateway4: 192.168.1.1
      nameservers:
        addresses: [8.8.8.8, 8.8.4.4]
EOF
            netplan apply
        "
    fi
}

# Generate SSH keys if they don't exist
generate_ssh_keys() {
    if [ ! -f ~/.ssh/id_rsa ]; then
        print_status "Generating SSH key pair..."
        ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""
    fi
}

# Copy SSH keys to VMs
copy_ssh_keys() {
    print_status "Copying SSH public key to VMs..."
    
    if [ "$CONTROLLER_EXISTS" != true ]; then
        multipass exec "$CONTROLLER_VM_NAME" -- mkdir -p /home/ubuntu/.ssh
        cat ~/.ssh/id_rsa.pub | multipass exec "$CONTROLLER_VM_NAME" -- tee -a /home/ubuntu/.ssh/authorized_keys
        multipass exec "$CONTROLLER_VM_NAME" -- chown -R ubuntu:ubuntu /home/ubuntu/.ssh
        multipass exec "$CONTROLLER_VM_NAME" -- chmod 700 /home/ubuntu/.ssh
        multipass exec "$CONTROLLER_VM_NAME" -- chmod 600 /home/ubuntu/.ssh/authorized_keys
    fi

    if [ "$COMPUTE_EXISTS" != true ]; then
        multipass exec "$COMPUTE_VM_NAME" -- mkdir -p /home/ubuntu/.ssh
        cat ~/.ssh/id_rsa.pub | multipass exec "$COMPUTE_VM_NAME" -- tee -a /home/ubuntu/.ssh/authorized_keys
        multipass exec "$COMPUTE_VM_NAME" -- chown -R ubuntu:ubuntu /home/ubuntu/.ssh
        multipass exec "$COMPUTE_VM_NAME" -- chmod 700 /home/ubuntu/.ssh
        multipass exec "$COMPUTE_VM_NAME" -- chmod 600 /home/ubuntu/.ssh/authorized_keys
    fi
}

# Test connectivity
test_connectivity() {
    print_status "Testing connectivity to VMs..."
    
    # Test controller VM
    if ping -c 1 "$CONTROLLER_IP" &> /dev/null; then
        print_status "Controller VM is reachable at $CONTROLLER_IP"
    else
        print_warning "Controller VM is not reachable. You may need to wait a bit longer."
    fi

    # Test compute VM
    if ping -c 1 "$COMPUTE_IP" &> /dev/null; then
        print_status "Compute VM is reachable at $COMPUTE_IP"
    else
        print_warning "Compute VM is not reachable. You may need to wait a bit longer."
    fi
}

# Display VM information
display_vm_info() {
    print_status "VM Information:"
    echo "========================================"
    echo "Controller VM:"
    echo "  Name: $CONTROLLER_VM_NAME"
    echo "  IP: $CONTROLLER_IP"
    echo "  Memory: $CONTROLLER_MEMORY"
    echo "  CPUs: $CONTROLLER_CPU"
    echo "  Disk: $DISK_SIZE"
    echo ""
    echo "Compute VM:"
    echo "  Name: $COMPUTE_VM_NAME"
    echo "  IP: $COMPUTE_IP"
    echo "  Memory: $COMPUTE_MEMORY"
    echo "  CPUs: $COMPUTE_CPU"
    echo "  Disk: $DISK_SIZE"
    echo "========================================"
    echo ""
    print_status "Next steps:"
    echo "1. Run: ansible-playbook site.yml"
    echo "2. Access Horizon at: http://$CONTROLLER_IP/horizon"
    echo "3. Login with: admin / admin123"
}

# Main execution
main() {
    print_status "Starting OpenStack Lab VM creation..."
    
    check_multipass
    check_existing_vms
    generate_ssh_keys
    
    create_controller_vm
    create_compute_vm
    copy_ssh_keys
    
    test_connectivity
    display_vm_info
    
    print_status "VM creation completed successfully!"
}

# Run main function
main "$@"
