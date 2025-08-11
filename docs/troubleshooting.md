# OpenStack Lab Troubleshooting Guide

## Common Issues and Solutions

### 1. VM Creation Issues

#### Issue: Cannot create VMs
**Solutions:**
```bash
# Check compute service
systemctl status nova-compute
openstack hypervisor list

# Check logs
journalctl -u nova-compute -f
```

#### Issue: VM stuck in BUILD state
**Solutions:**
```bash
# Check disk space
df -h

# Check memory
free -h

# Check libvirt
systemctl status libvirtd
```

### 2. Network Issues

#### Issue: VMs cannot reach external network
**Solutions:**
```bash
# Check router
openstack router list
openstack router show <router-id>

# Check L3 agent
openstack network agent list --agent-type l3
```

#### Issue: VMs cannot communicate
**Solutions:**
```bash
# Check DHCP agent
openstack network agent list --agent-type dhcp

# Check security groups
openstack security group rule list default
```

### 3. Authentication Issues

#### Issue: Cannot authenticate
**Solutions:**
```bash
# Check Keystone
systemctl status keystone
journalctl -u keystone -f

# Source environment
source /opt/openstack/admin-openrc.sh
```

### 4. Database Issues

#### Issue: MySQL connection errors
**Solutions:**
```bash
# Check MySQL
systemctl status mysql
mysql -u root -p -e "SHOW DATABASES;"
```

### 5. Service Issues

#### Issue: Services fail to start
**Solutions:**
```bash
# Check all services
systemctl status openstack-*

# Check logs
journalctl -u <service-name> -f
```

## Debug Commands

### System Status
```bash
# Resources
htop
df -h
free -h

# Network
ip addr show
ip route show

# Services
systemctl list-units --type=service --state=running
```

### OpenStack Status
```bash
# Services
openstack service list

# Endpoints
openstack endpoint list

# Networks
openstack network list
```

### Log Analysis
```bash
# Follow logs
journalctl -u nova-api -f
journalctl -u neutron-server -f

# Check errors
journalctl -u nova-compute --since "1 hour ago" | grep ERROR
```

## Recovery Procedures

### Restart Services
```bash
sudo systemctl restart keystone
sudo systemctl restart glance-api
sudo systemctl restart nova-api
sudo systemctl restart neutron-server
```

### Reset Network
```bash
sudo systemctl restart neutron-dhcp-agent
sudo systemctl restart neutron-l3-agent
sudo systemctl restart openvswitch-switch
```

## Prevention Tips

1. **Monitor Resources**: Check disk, memory, CPU regularly
2. **Backup Configurations**: Save important configs
3. **Update Logs**: Configure log rotation
4. **Document Changes**: Keep track of modifications
