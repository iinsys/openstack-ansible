# Contributing to OpenStack Ansible Lab

Thank you for your interest in contributing! This guide helps you get started.

## 🤝 How to Contribute

### Types of Contributions

- **Bug Reports**: Report issues you encounter
- **Feature Requests**: Suggest new features
- **Documentation**: Improve or add docs
- **Code**: Submit improvements or fixes
- **Testing**: Test and report findings

### Getting Started

1. **Fork the Repository**
   ```bash
   git clone https://github.com/your-username/openstack-ansible.git
   cd openstack-ansible
   ```

2. **Create a Feature Branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Make Your Changes**
   - Follow coding standards
   - Test thoroughly
   - Update documentation

4. **Commit and Push**
   ```bash
   git add .
   git commit -m "feat: add new feature"
   git push origin feature/your-feature-name
   ```

5. **Create Pull Request**

## 📋 Guidelines

### Code Standards

- **Ansible**: Follow Ansible best practices
- **Python**: Follow PEP 8
- **Shell Scripts**: Use consistent formatting
- **Documentation**: Clear, concise language

### Commit Messages

Use conventional commit format:
```
type(scope): description
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`

Examples:
```
feat(roles): add new keystone configuration
fix(networking): resolve DHCP agent issue
docs(readme): update installation guide
```

### Testing

Before submitting:

1. **Test Setup**
   ```bash
   ./setup.sh
   ```

2. **Test VM Creation**
   ```bash
   ./scripts/create-vms.sh
   ```

3. **Test Deployment**
   ```bash
   ansible-playbook site.yml
   ```

4. **Test OpenStack**
   - Verify Horizon access
   - Test VM creation
   - Test networking

## 🐛 Reporting Issues

### Bug Report Template

```markdown
**Description**
Brief description of the issue

**Steps to Reproduce**
1. Step 1
2. Step 2
3. Step 3

**Expected vs Actual**
What you expected vs what happened

**Environment**
- OS: [e.g., macOS 14.0]
- Multipass: [version]
- Ansible: [version]
```

## 📚 Documentation

### Writing Guidelines

- Use clear, concise language
- Include code examples
- Add diagrams for complex concepts
- Keep docs up to date

### Structure

- **README.md**: Project overview
- **docs/architecture.md**: Architecture details
- **docs/networking.md**: Networking concepts
- **docs/troubleshooting.md**: Common issues

## 🔧 Development Setup

### Prerequisites

Before contributing, ensure you have the following:

#### Required Software
- **Multipass** 1.8.0+ - [Installation Guide](https://multipass.run/docs/installing-on-macos)
- **Ansible** 2.9.0+ - [Installation Guide](https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html)
- **Python** 3.8+ - [Download](https://www.python.org/downloads/)
- **Git** - [Download](https://git-scm.com/downloads)

#### System Requirements
- **RAM**: 8GB minimum (16GB recommended)
- **Storage**: 20GB free space
- **CPU**: 4 cores minimum
- **OS**: macOS 10.15+, Ubuntu 20.04+, or Windows with WSL2

#### Quick Installation Commands

**macOS:**
```bash
brew install --cask multipass
brew install ansible python3 git
```

**Ubuntu/Debian:**
```bash
sudo snap install multipass
sudo apt update
sudo apt install ansible python3 python3-pip git
```

**CentOS/RHEL:**
```bash
sudo yum install epel-release
sudo yum install ansible python3 python3-pip git
```

#### Verification
```bash
multipass version
ansible --version
python3 --version
git --version
```

### Local Development

```bash
# Clone and setup
git clone https://github.com/your-username/openstack-ansible.git
cd openstack-ansible
./setup.sh

# Configure environment
cp env.example .env
# Edit .env with your preferences

# Test changes
./scripts/create-vms.sh
ansible-playbook site.yml
```

## 📞 Getting Help

- **GitHub Issues**: Bug reports and features
- **GitHub Discussions**: Questions and discussion
- **Pull Requests**: Code contributions

## 🙏 Recognition

Contributors are recognized in:
- README.md contributors section
- Release notes
- GitHub contributors graph

Thank you for helping make OpenStack more accessible! 🚀
