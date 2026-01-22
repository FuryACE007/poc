#!/bin/bash

# Tokenized Fund System - Git Submodules Setup Script
# This script sets up the monorepo structure with Git submodules

set -e

echo "🚀 Setting up Tokenized Fund System with Git submodules..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if we're in the right directory
if [[ ! -f "README.md" ]] || [[ ! -d "contracts" ]] || [[ ! -d "backend" ]]; then
    print_error "Please run this script from the root of the tokenized-fund-system project"
    print_error "Expected files: README.md, contracts/, backend/"
    exit 1
fi

# Backup current state
print_status "Creating backup of current state..."
cp -r contracts contracts_backup
cp -r backend backend_backup

# Clean up contracts for submodule setup
print_status "Setting up contracts submodule..."
rm -rf contracts
mkdir contracts
cd contracts

# Initialize contracts as a git repository
git init
git config user.name "Tokenized Fund System"
git config user.email "system@tokenizedfund.com"

# Copy back the contracts content
cp -r ../contracts_backup/* . 2>/dev/null || true
cp -r ../contracts_backup/.* . 2>/dev/null || true

# Create .gitignore for contracts
cat > .gitignore << 'EOF'
# Compiler files
out/

# Dependencies
lib/

# IDE files
.vscode/
.idea/

# OS generated files
.DS_Store
.DS_Store?
._*
.Spotlight-V100
.Trashes
ehthumbs.db
Thumbs.db

# Logs
*.log

# Environment variables
.env
.env.local

# Foundry
cache/
broadcast/

# Temporary files
*.tmp
*.swp
EOF

# Add and commit contracts
git add .
git commit -m "Initial commit: FundToken smart contract with compliance features

- ERC-20 token with metadata hash enforcement
- Overloaded functions requiring compliance data
- Comprehensive test suite
- Foundry deployment scripts"

cd ..

# Clean up backend for submodule setup
print_status "Setting up backend submodule..."
rm -rf backend
mkdir backend
cd backend

# Initialize backend as a git repository
git init
git config user.name "Tokenized Fund System"
git config user.email "system@tokenizedfund.com"

# Copy back the backend content
cp -r ../backend_backup/* . 2>/dev/null || true
cp -r ../backend_backup/.* . 2>/dev/null || true

# Create .gitignore for backend
cat > .gitignore << 'EOF'
# Dependencies
node_modules/
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Build outputs
dist/
build/

# Environment variables
.env
.env.local
.env.development.local
.env.test.local
.env.production.local

# IDE files
.vscode/
.idea/
*.swp
*.swo

# OS generated files
.DS_Store
.DS_Store?
._*
.Spotlight-V100
.Trashes
ehthumbs.db
Thumbs.db

# Logs
logs/
*.log

# Runtime data
pids/
*.pid
*.seed
*.pid.lock

# Coverage directory used by tools like istanbul
coverage/

# TypeScript cache
*.tsbuildinfo

# Optional npm cache directory
.npm

# Optional eslint cache
.eslintcache

# Temporary files
*.tmp
*.temp
EOF

# Add and commit backend
git add .
git commit -m "Initial commit: NestJS API for FundToken interaction

- REST API with ethers.js v6 integration
- Swagger documentation with interactive UI
- Compliance metadata hash generation
- Input validation and error handling"

cd ..

# Set up root repository with submodules
print_status "Setting up root monorepo..."

# Remove backups
rm -rf contracts_backup backend_backup

# Add submodules to root
git submodule add ./contracts contracts
git submodule add ./backend backend

# Create root .gitignore
cat > .gitignore << 'EOF'
# IDE files
.vscode/
.idea/

# OS generated files
.DS_Store
.DS_Store?
._*
.Spotlight-V100
.Trashes
ehthumbs.db
Thumbs.db

# Logs
*.log

# Environment variables
.env
.env.local

# Temporary files
*.tmp
*.swp

# Build artifacts
dist/
build/

# Dependencies (handled by submodules)
node_modules/
EOF

# Add root files and commit
git add .
git commit -m "Initial commit: Tokenized Fund System monorepo

- Root coordination repository
- Contracts submodule: FundToken smart contract
- Backend submodule: NestJS API with Swagger docs

Features:
- Compliance-enforced ERC-20 token
- Metadata hash requirements for all operations
- ethers.js v6 integration with overloaded functions
- Interactive API documentation
- Comprehensive test coverage"

print_success "✅ Git submodules setup complete!"
print_status ""
print_status "Repository structure:"
echo "  tokenized-fund-system/"
echo "  ├── .git/                    # Root repository"
echo "  ├── contracts/               # Submodule: Smart contracts"
echo "  ├── backend/                 # Submodule: NestJS API"
echo "  ├── README.md               # Project documentation"
echo "  └── setup-submodules.sh     # This setup script"
print_status ""
print_status "Next steps:"
echo "  1. Push to remote repository:"
echo "     git remote add origin <your-repo-url>"
echo "     git push -u origin main"
echo ""
echo "  2. Clone on other machines:"
echo "     git clone --recursive <your-repo-url>"
echo ""
echo "  3. Update submodules:"
echo "     git submodule update --init --recursive"
print_status ""
print_success "🎉 Setup complete! Ready for development."