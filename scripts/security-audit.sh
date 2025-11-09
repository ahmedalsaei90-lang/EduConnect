#!/bin/bash
# Security Audit Script

set -e

echo "========================================="
echo "  EduConnect Security Audit"
echo "========================================="
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 1. Check for npm vulnerabilities
echo "1. Checking npm dependencies for vulnerabilities..."
echo "------------------------------------------------"
npm audit --production
echo ""

# 2. Check for outdated packages
echo "2. Checking for outdated packages..."
echo "------------------------------------------------"
npm outdated || true
echo ""

# 3. Check for secrets in code
echo "3. Scanning for potential secrets..."
echo "------------------------------------------------"
if command -v git-secrets &> /dev/null; then
    git secrets --scan || echo -e "${YELLOW}Warning: Potential secrets found${NC}"
else
    echo -e "${YELLOW}git-secrets not installed. Skipping secret scan.${NC}"
    echo "Install with: brew install git-secrets (Mac) or apt-get install git-secrets (Linux)"
fi
echo ""

# 4. Check environment files
echo "4. Checking for sensitive files in git..."
echo "------------------------------------------------"
if [ -f .env ]; then
    if git ls-files .env &> /dev/null; then
        echo -e "${RED}ERROR: .env file is tracked in git!${NC}"
        exit 1
    else
        echo -e "${GREEN}OK: .env is not tracked${NC}"
    fi
else
    echo -e "${YELLOW}Warning: No .env file found${NC}"
fi
echo ""

# 5. Check for hardcoded credentials
echo "5. Scanning for hardcoded credentials..."
echo "------------------------------------------------"
if grep -r -i "password\s*=\s*['\"][^'\"]*['\"]" src/ --exclude-dir=node_modules || \
   grep -r -i "api[_-]?key\s*=\s*['\"][^'\"]*['\"]" src/ --exclude-dir=node_modules || \
   grep -r -i "secret\s*=\s*['\"][^'\"]*['\"]" src/ --exclude-dir=node_modules; then
    echo -e "${RED}Warning: Potential hardcoded credentials found!${NC}"
else
    echo -e "${GREEN}OK: No hardcoded credentials detected${NC}"
fi
echo ""

# 6. Check CSP headers
echo "6. Verifying security headers configuration..."
echo "------------------------------------------------"
if grep -q "Content-Security-Policy" nginx.conf netlify.toml vercel.json 2>/dev/null; then
    echo -e "${GREEN}OK: CSP headers configured${NC}"
else
    echo -e "${YELLOW}Warning: CSP headers not found in configuration${NC}"
fi
echo ""

# 7. Check TypeScript strict mode
echo "7. Verifying TypeScript strict mode..."
echo "------------------------------------------------"
if grep -q '"strict": true' tsconfig.json; then
    echo -e "${GREEN}OK: TypeScript strict mode enabled${NC}"
else
    echo -e "${RED}Warning: TypeScript strict mode not enabled${NC}"
fi
echo ""

# 8. Summary
echo "========================================="
echo "  Security Audit Complete"
echo "========================================="
echo ""
echo -e "${GREEN}Recommendations:${NC}"
echo "  1. Regularly run 'npm audit' and fix vulnerabilities"
echo "  2. Keep dependencies up to date"
echo "  3. Never commit sensitive data to git"
echo "  4. Use environment variables for secrets"
echo "  5. Enable all security headers in production"
echo "  6. Use HTTPS in production"
echo "  7. Implement rate limiting on backend"
echo "  8. Regular security audits and penetration testing"
echo ""
