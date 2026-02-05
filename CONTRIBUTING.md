# Contributing to High-Availability SRE Lab & Chaos Engineering

Thank you for your interest in contributing to this project! This document provides guidelines and instructions for contributing.

## How to Contribute

### Reporting Issues

If you find a bug or have a suggestion, please open an issue with:
- Clear description of the issue
- Steps to reproduce (if applicable)
- Expected vs actual behavior
- Environment details (Kubernetes version, Istio version, etc.)

### Contributing Code

1. **Fork the repository**
2. **Create a feature branch**: `git checkout -b feature/your-feature-name`
3. **Make your changes**
4. **Test your changes**: Ensure all components work correctly
5. **Commit your changes**: Use clear, descriptive commit messages
6. **Push to your fork**: `git push origin feature/your-feature-name`
7. **Open a Pull Request**: Provide a clear description of your changes

## Code Style

### Terraform

- Use consistent formatting: `terraform fmt`
- Follow Terraform best practices
- Document variables and outputs

### Kubernetes Manifests

- Use consistent indentation (2 spaces)
- Include comments for complex configurations
- Follow Kubernetes best practices
- Include resource limits and requests

### Documentation

- Use Markdown format
- Include code examples where relevant
- Keep documentation up to date

## Areas for Contribution

### New Features

- Additional chaos experiments
- New Grafana dashboards
- Enhanced monitoring capabilities
- Additional microservices examples

### Improvements

- Performance optimizations
- Security enhancements
- Documentation improvements
- Bug fixes

### Examples

- More complex microservices architectures
- Additional deployment strategies
- Integration examples

## Testing

Before submitting a PR, please:

1. Test your changes in a development environment
2. Verify all components deploy correctly
3. Test chaos experiments (if applicable)
4. Verify observability stack functionality
5. Check documentation for accuracy

## Questions?

If you have questions, please:
- Open an issue for discussion
- Check existing documentation
- Review similar implementations

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

**Thank you for contributing to this project!**
