#!/bin/bash

# OpenStack Lab Setup Script
# This script helps set up the environment for the OpenStack lab

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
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

print_header() {
    echo -e "${BLUE}=======================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}=======================================${NC}"
}

# Check if running on macOS
check_os() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        print_status "Detected macOS"
    else
        print_warning "This script is optimized for macOS. Some features may not work on other systems."
    fi
}

# Check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check Multipass
    if ! command -v multipass &> /dev/null; then
        print_error "Multipass is not installed. Please install it first."
        print_status "Installation instructions: https://multipass.run/docs/installing-on-macos"
        exit 1
    fi
    
    # Check Ansible
    if ! command -v ansible &> /dev/null; then
        print_error "Ansible is not installed. Please install it first."
        print_status "Installation: brew install ansible (macOS) or sudo apt install ansible (Linux)"
        exit 1
    fi
    
    # Check Python
    if ! command -v python3 &> /dev/null; then
        print_error "Python 3 is not installed. Please install it first."
        print_status "Installation: brew install python3 (macOS) or sudo apt install python3 (Linux)"
        exit 1
    fi
    
    # Check Git
    if ! command -v git &> /dev/null; then
        print_error "Git is not installed. Please install it first."
        print_status "Installation: brew install git (macOS) or sudo apt install git (Linux)"
        exit 1
    fi
    
    # Check system resources (basic check)
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS - check available memory
        available_mem=$(vm_stat | grep "Pages free:" | awk '{print $3}' | sed 's/\.//')
        available_mem_mb=$((available_mem * 4096 / 1024 / 1024))
        if [ $available_mem_mb -lt 8000 ]; then
            print_warning "Available memory is less than 8GB. Performance may be affected."
        fi
    else
        # Linux - check available memory
        available_mem_mb=$(free -m | awk 'NR==2{print $7}')
        if [ $available_mem_mb -lt 8000 ]; then
            print_warning "Available memory is less than 8GB. Performance may be affected."
        fi
    fi
    
    print_status "All prerequisites are satisfied!"
}

# Check and install Homebrew
install_homebrew() {
    if ! command -v brew &> /dev/null; then
        print_status "Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    else
        print_status "Homebrew is already installed"
    fi
}

# Install Multipass
install_multipass() {
    if ! command -v multipass &> /dev/null; then
        print_status "Installing Multipass..."
        brew install --cask multipass
    else
        print_status "Multipass is already installed"
    fi
}

# Install Ansible
install_ansible() {
    if ! command -v ansible &> /dev/null; then
        print_status "Installing Ansible..."
        brew install ansible
    else
        print_status "Ansible is already installed"
        ansible --version
    fi
}

# Install Python dependencies
install_python_deps() {
    print_status "Installing Python dependencies..."
    
    # Check if pip is available
    if ! command -v pip3 &> /dev/null; then
        print_error "pip3 is not available. Please install Python 3 first."
        exit 1
    fi
    
    # Install requirements
    pip3 install -r requirements.txt
}

# Generate SSH keys
generate_ssh_keys() {
    if [ ! -f ~/.ssh/id_rsa ]; then
        print_status "Generating SSH key pair..."
        ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""
        print_status "SSH key pair generated successfully"
    else
        print_status "SSH key pair already exists"
    fi
}

# Create cloud-init files
create_cloud_init() {
    print_status "Creating cloud-init configuration files..."
    
    # Controller cloud-init
    cat > cloud-init-controller.yaml << 'EOF'
#cloud-config
package_update: true
package_upgrade: true
packages:
  - python3
  - python3-pip
  - python3-dev
  - build-essential
  - git
  - curl
  - wget
  - vim
  - htop
  - net-tools
  - bridge-utils
  - openvswitch-switch
  - openvswitch-common

users:
  - name: ubuntu
    sudo: ALL=(ALL) NOPASSWD:ALL
    shell: /bin/bash

ssh_pwauth: false
disable_root: true

runcmd:
  - systemctl enable openvswitch-switch
  - systemctl start openvswitch-switch
EOF

    # Compute cloud-init
    cat > cloud-init-compute.yaml << 'EOF'
#cloud-config
package_update: true
package_upgrade: true
packages:
  - python3
  - python3-pip
  - python3-dev
  - build-essential
  - git
  - curl
  - wget
  - vim
  - htop
  - net-tools
  - bridge-utils
  - openvswitch-switch
  - openvswitch-common
  - qemu-kvm
  - libvirt-daemon-system
  - libvirt-clients
  - bridge-utils

users:
  - name: ubuntu
    sudo: ALL=(ALL) NOPASSWD:ALL
    shell: /bin/bash

ssh_pwauth: false
disable_root: true

runcmd:
  - systemctl enable openvswitch-switch
  - systemctl start openvswitch-switch
  - systemctl enable libvirtd
  - systemctl start libvirtd
  - usermod -a -G libvirt ubuntu
EOF

    print_status "Cloud-init files created successfully"
}

# Test environment
test_environment() {
    print_status "Testing environment..."
    
    # Test Multipass
    if multipass version &> /dev/null; then
        print_status "✓ Multipass is working"
    else
        print_error "✗ Multipass is not working"
    fi
    
    # Test Ansible
    if ansible --version &> /dev/null; then
        print_status "✓ Ansible is working"
    else
        print_error "✗ Ansible is not working"
    fi
    
    # Test SSH keys
    if [ -f ~/.ssh/id_rsa ]; then
        print_status "✓ SSH keys exist"
    else
        print_error "✗ SSH keys not found"
    fi
}

# Display next steps
display_next_steps() {
    print_header "Setup Complete!"
    
    echo "Your OpenStack lab environment is ready!"
    echo ""
    echo "Next steps:"
    echo "1. Create VMs: ./scripts/create-vms.sh"
    echo "2. Deploy OpenStack: ansible-playbook site.yml"
    echo "3. Access Horizon: http://192.168.1.10/horizon"
    echo ""
    echo "Documentation:"
    echo "- README.md: Project overview and quick start"
    echo "- docs/architecture.md: Detailed architecture"
    echo "- docs/networking.md: Networking guide"
    echo "- docs/troubleshooting.md: Troubleshooting guide"
    echo ""
    echo "Happy learning! 🚀"
}

# Main execution
main() {
    print_header "OpenStack Lab Setup"
    
    check_os
    check_prerequisites
    install_homebrew
    install_multipass
    install_ansible
    install_python_deps
    generate_ssh_keys
    create_cloud_init
    test_environment
    display_next_steps
}

# Run main function
main "$@"
