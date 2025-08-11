# OpenStack Architecture Documentation

## Overview

This document provides a detailed explanation of the OpenStack architecture used in this learning lab, including component interactions, data flow, and deployment considerations.

## System Architecture

### Component Diagram

![Detailed OpenStack Architecture](images/component-diagram.png)

**Detailed Component Breakdown:**

**Controller Node Services:**
- **Identity Service (Keystone)**: User authentication, authorization, and service catalog
- **Image Service (Glance)**: VM image storage, metadata management, and image sharing
- **Compute Controller (Nova)**: VM scheduling, resource allocation, and compute orchestration
- **Network Controller (Neutron)**: Virtual network management, routing, and security groups
- **Infrastructure**: Database (MySQL), message queue (RabbitMQ), caching (Memcached), web server (Apache)

**Compute Node Services:**
- **Compute Service (Nova)**: Direct VM management, hypervisor interaction, and resource monitoring
- **Network Agent (Neutron)**: Local network configuration, bridge management, and traffic routing
- **Storage**: Local disk storage for VM instances and images

**Network Infrastructure:**
- **Provider Network**: Physical network connectivity and external access
- **Service Communication**: RPC calls, database connections, and message queuing

## Service Interactions

### 1. Authentication Flow (Keystone)

![Authentication Flow](images/authentication-flow-keystone.png)

**Authentication Process:**
- **User Login**: User provides credentials through Horizon dashboard
- **Token Request**: Horizon sends authentication request to Keystone API
- **Credential Validation**: Keystone validates credentials against MySQL database
- **Token Generation**: Keystone creates JWT token with user permissions and roles
- **Service Catalog**: Token includes list of available OpenStack services
- **Dashboard Access**: User receives token and can access OpenStack services

**Token Contents:**
- User ID and project information
- Assigned roles and permissions
- Service endpoints and URLs
- Token expiration time

### 2. Instance Creation Flow

![Instance Creation Flow](images/instance-creation-flow.png)

**VM Creation Process:**
- **Request Initiation**: User requests VM creation through Nova API
- **Authentication**: Nova validates user token with Keystone
- **Image Retrieval**: Nova fetches VM image metadata from Glance
- **Network Allocation**: Neutron allocates network resources and IP addresses
- **Host Selection**: Nova Scheduler finds suitable compute host
- **VM Building**: Nova Compute creates VM using hypervisor (KVM/QEMU)
- **Network Configuration**: Neutron Agent configures VM networking
- **Instance Ready**: VM becomes available for use

**Key Steps:**
1. Image download and disk creation
2. Network interface configuration
3. Security group application
4. VM startup and monitoring

## Network Architecture

### Provider Network Setup

![Provider Network Architecture](images/provider-network-setup.png)

**Network Architecture:**
- **Controller Node**: Central network management
  - **eth0**: Management interface for VM control
  - **br-ex**: External bridge for provider network
  - **Neutron Server**: Network orchestration and control

- **Compute Node**: VM execution and local networking
  - **eth0**: Management interface for VM control
  - **br-ex**: External bridge for provider network
  - **Neutron Agent**: Local network configuration
  - **VM Instance**: Virtual machine with network interface

- **Provider Network**: External connectivity
  - **Gateway (192.168.1.1)**: Internet access point
  - **DHCP Range (192.168.1.100-200)**: IP allocation for VMs
  - **Floating IPs**: Public IP addresses for external access

**Network Flow:**
- VMs connect to br-ex bridge for external access
- Floating IPs provide public internet connectivity
- NAT enables private-to-public IP translation
