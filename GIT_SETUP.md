# Git Submodules Setup Guide

This guide explains how to set up the Tokenized Fund System as a monorepo with Git submodules.

## Why Git Submodules?

Git submodules allow us to maintain separate repositories for:
- **Smart Contracts**: Versioned independently for deployments
- **Backend API**: Versioned independently for releases
- **Root Coordination**: Manages overall project versioning

Benefits:
- Independent deployment cycles
- Separate CI/CD pipelines
- Clear separation of concerns
- Maintainable dependency management

## Repository Structure

```
tokenized-fund-system/
├── .git/                    # Root repository
├── contracts/               # Submodule: Smart contracts (Foundry)
├── backend/                 # Submodule: NestJS API
├── README.md               # Project documentation
├── GIT_SETUP.md            # This guide
└── setup-submodules.sh     # Automated setup script
```

## Automated Setup

Run the provided setup script:

```bash
chmod +x setup-submodules.sh
./setup-submodules.sh
```

This will:
1. Set up contracts as a submodule
2. Set up backend as a submodule
3. Configure the root repository
4. Add appropriate .gitignore files

## Manual Setup (Alternative)

If the script doesn't work, follow these steps:

### 1. Initialize Root Repository

```bash
# Rename/move to desired location
mv poc tokenized-fund-system
cd tokenized-fund-system

# Initialize root repo
git init
git add README.md GIT_SETUP.md
git commit -m "Initial commit: Root monorepo setup"
```

### 2. Set Up Contracts Submodule

```bash
# Move contracts to temporary location
mv contracts contracts_temp

# Create new contracts directory and init as submodule
mkdir contracts
cd contracts
git init

# Copy content back
cp -r ../contracts_temp/* .
cp -r ../contracts_temp/.* . 2>/dev/null || true

# Create .gitignore
cat > .gitignore << 'EOF'
out/
lib/
.vscode/
.idea/
.DS_Store
*.log
.env
cache/
broadcast/
*.tmp
*.swp
EOF

# Commit contracts
git add .
git commit -m "Initial commit: FundToken smart contract"

# Go back to root and add as submodule
cd ..
git submodule add ./contracts contracts
rm -rf contracts_temp
```

### 3. Set Up Backend Submodule

```bash
# Move backend to temporary location
mv backend backend_temp

# Create new backend directory and init as submodule
mkdir backend
cd backend
git init

# Copy content back
cp -r ../backend_temp/* .
cp -r ../backend_temp/.* . 2>/dev/null || true

# Create .gitignore
cat > .gitignore << 'EOF'
node_modules/
dist/
.env
.env.local
.vscode/
.idea/
.DS_Store
*.log
coverage/
*.tsbuildinfo
*.tmp
*.swp
EOF

# Commit backend
git add .
git commit -m "Initial commit: NestJS API"

# Go back to root and add as submodule
cd ..
git submodule add ./backend backend
rm -rf backend_temp
```

### 4. Finalize Root Repository

```bash
# Create root .gitignore
cat > .gitignore << 'EOF'
.vscode/
.idea/
.DS_Store
*.log
.env
*.tmp
*.swp
dist/
build/
node_modules/
EOF

# Commit everything
git add .
git commit -m "Complete monorepo setup with submodules"
```

## Working with Submodules

### Cloning the Repository

```bash
# Clone with submodules
git clone --recursive <repository-url>
cd tokenized-fund-system

# Or clone and initialize submodules separately
git clone <repository-url>
cd tokenized-fund-system
git submodule update --init --recursive
```

### Updating Submodules

```bash
# Update all submodules to latest commit on their tracked branch
git submodule update --remote

# Update specific submodule
git submodule update --remote contracts
git submodule update --remote backend
```

### Making Changes

```bash
# Work in contracts
cd contracts
git checkout -b feature/new-contract
# Make changes...
git add .
git commit -m "Add new contract feature"
git push origin feature/new-contract

# Work in backend
cd ../backend
git checkout -b feature/new-endpoint
# Make changes...
git add .
git commit -m "Add new API endpoint"
git push origin feature/new-endpoint

# Update root to point to new commits
cd ..
git submodule set-branch --branch feature/new-contract contracts
git submodule set-branch --branch feature/new-endpoint backend
git add .
git commit -m "Update submodules to latest features"
```

### Pushing Changes

```bash
# Push root repository
git push origin main

# Push submodules (if needed)
git submodule foreach git push
```

## Development Workflow

### Daily Development

```bash
# Pull latest changes
git pull --recurse-submodules

# Work in contracts
cd contracts
git pull origin main
# Make changes...

# Work in backend
cd ../backend
npm install  # if dependencies changed
npm run start:dev
# Make changes...
```

### CI/CD Considerations

Each submodule can have its own CI/CD pipeline:

- **Contracts**: Foundry tests, deployment scripts
- **Backend**: Node.js tests, API deployment
- **Root**: Integration tests, release coordination

### Version Tagging

```bash
# Tag a release
git tag -a v1.0.0 -m "Release v1.0.0"
git submodule foreach git tag -a v1.0.0 -m "Release v1.0.0"
git push --tags
git submodule foreach git push --tags
```

## Troubleshooting

### Submodule Not Initialized

```bash
# Check submodule status
git submodule status

# Initialize missing submodules
git submodule update --init --recursive
```

### Submodule Out of Sync

```bash
# Reset submodules to committed state
git submodule foreach git reset --hard
git submodule update --init --recursive
```

### Permission Issues

If you encounter permission issues with submodules:

```bash
# Fix permissions
chmod -R 755 .
git submodule foreach chmod -R 755 .
```

## Best Practices

1. **Always commit submodule changes**: When updating submodule pointers, commit the changes to the root repo
2. **Keep submodules updated**: Regularly pull changes from submodules
3. **Use descriptive commit messages**: Clearly indicate what changed in each submodule
4. **Test integration**: Before pushing root changes, ensure submodules work together
5. **Document dependencies**: Keep track of which versions work together

## Remote Repository Setup

When pushing to a remote repository:

```bash
# Add remote
git remote add origin <your-repo-url>

# Push with submodules
git push -u origin main
git submodule foreach git push -u origin main
```

## Migration from Monorepo

If you need to convert back to a regular monorepo:

```bash
# Remove submodules
git submodule deinit -f .
git rm -f contracts backend
rm -rf .git/modules

# Add as regular directories
git add contracts backend
git commit -m "Convert to regular monorepo"
```

This setup provides flexibility for independent development while maintaining coordination through the root repository.