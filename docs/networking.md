# OpenStack Networking Guide

## Overview

This document explains the networking architecture for the Minimal OpenStack Cloud Lab.

## Network Architecture

### Physical Layout

![Network Layout](images/physical-layout.png)

**Physical Network Structure:**
- **Host Machine**: Your computer running the lab
  - **Your Computer**: Local machine with Multipass installed
  - **Multipass**: VM management and orchestration tool

- **Virtual Network (192.168.1.0/24)**: Internal network for OpenStack VMs
  - **Gateway (192.168.1.1)**: Internet connectivity for all VMs
  - **Controller (192.168.1.10)**: OpenStack management and API services
  - **Compute (192.168.1.11)**: VM execution and local networking

- **Provider Network**: External network connectivity
  - **br-ex Bridge**: Network bridge for external access
  - **Floating IPs (192.168.1.100-200)**: Public IP addresses for VM access

**Network Flow:**
- Host machine manages VMs through Multipass
- VMs communicate through internal network
- External access provided through provider network

## Network Components

### 1. Provider Network
- **Purpose**: Connect VMs to external networks
- **Range**: 192.168.1.0/24
- **Gateway**: 192.168.1.1
- **Floating IPs**: 192.168.1.100-200

### 2. Tenant Networks
- **Purpose**: Isolated networks for projects
- **Range**: 10.0.0.0/24
- **Isolation**: Per project

## Configuration Commands

### Create Provider Network
```bash
openstack network create \
  --provider-physical-network provider \
  --provider-network-type flat \
  --external \
  provider

openstack subnet create \
  --network provider \
  --allocation-pool start=192.168.1.100,end=192.168.1.200 \
  --dns-nameserver 8.8.8.8 \
  --gateway 192.168.1.1 \
  --subnet-range 192.168.1.0/24 \
  provider
```

### Create Tenant Network
```bash
openstack network create demo-network

openstack subnet create \
  --network demo-network \
  --allocation-pool start=10.0.0.100,end=10.0.0.200 \
  --dns-nameserver 8.8.8.8 \
  --gateway 10.0.0.1 \
  --subnet-range 10.0.0.0/24 \
  demo-subnet
```

### Create Router
```bash
openstack router create demo-router
openstack router add subnet demo-router demo-subnet
openstack router set --external-gateway provider demo-router
```

## Security Groups

### Default Rules
```bash
# SSH access
openstack security group rule create \
  --protocol tcp --dst-port 22 default

# ICMP (ping)
openstack security group rule create \
  --protocol icmp default

# HTTP
openstack security group rule create \
  --protocol tcp --dst-port 80 default
```

## Floating IPs

```bash
# Allocate floating IP
openstack floating ip create provider

# Associate with instance
openstack server add floating ip demo-instance 192.168.1.100
```

## Troubleshooting

### Check Network Status
```bash
openstack network list
openstack subnet list
openstack router list
openstack port list
```

### Debug Commands
```bash
# Check bridges
sudo ovs-vsctl show
sudo brctl show

# Check namespaces
sudo ip netns list

# Check routing
sudo ip route show
```

### Common Issues

1. **VM cannot reach external network**
   - Verify router is connected to provider network
   - Check security group rules
   - Verify floating IP is associated

2. **VMs cannot communicate**
   - Verify VMs are on same network
   - Check security group rules
   - Verify DHCP agent is running

3. **DHCP not working**
   - Check DHCP agent status
   - Verify subnet configuration
   - Check network namespace

## Learning Exercises

1. **Basic Setup**: Create tenant network and launch VM
2. **External Access**: Set up router and floating IP
3. **Security**: Configure security groups
4. **Troubleshooting**: Debug network issues
