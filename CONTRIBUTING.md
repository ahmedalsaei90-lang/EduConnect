# Contributing to EduConnect

First off, thank you for considering contributing to EduConnect! It's people like you that make EduConnect such a great tool for education.

## Code of Conduct

By participating in this project, you are expected to uphold our Code of Conduct:
- Be respectful and inclusive
- Be collaborative
- Be patient and welcoming

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check the existing issues to avoid duplicates. When you create a bug report, include as many details as possible:

- **Use a clear and descriptive title**
- **Describe the exact steps to reproduce the problem**
- **Provide specific examples**
- **Describe the behavior you observed and what you expected**
- **Include screenshots if applicable**
- **Include your environment details** (OS, Node version, browser, etc.)

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. When creating an enhancement suggestion, include:

- **Use a clear and descriptive title**
- **Provide a detailed description of the suggested enhancement**
- **Explain why this enhancement would be useful**
- **List any alternatives you've considered**

### Pull Requests

1. **Fork the repository** and create your branch from `main`
2. **Make your changes** following our coding standards
3. **Write or update tests** as necessary
4. **Ensure the test suite passes** (`npm run test`)
5. **Ensure your code lints** (`npm run lint`)
6. **Format your code** (`npm run format`)
7. **Write a descriptive commit message** following our commit convention
8. **Submit the pull request**

## Development Workflow

### Setting Up Your Development Environment

1. Fork and clone the repository
2. Install dependencies: `npm install`
3. Copy `.env.example` to `.env.local` and configure
4. Start the development server: `npm run dev:all`

### Coding Standards

#### TypeScript
- Use TypeScript for all new code
- Enable strict mode
- Avoid using `any` - use proper types
- Document complex types with JSDoc comments

#### React
- Use functional components with hooks
- Follow React best practices
- Use meaningful component names
- Keep components small and focused
- Write self-documenting code with clear variable names

#### Styling
- Use Tailwind CSS utility classes
- Follow the existing design system
- Ensure responsive design for all screen sizes
- Test accessibility with screen readers

#### File Structure
```
ComponentName/
├── ComponentName.tsx       # Component implementation
├── ComponentName.test.tsx  # Unit tests
├── ComponentName.stories.tsx # Storybook stories
└── index.ts               # Barrel export
```

### Commit Messages

We use [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <subject>

<body>

<footer>
```

**Types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, missing semicolons, etc.)
- `refactor`: Code refactoring
- `perf`: Performance improvements
- `test`: Adding or updating tests
- `build`: Build system changes
- `ci`: CI configuration changes
- `chore`: Other changes that don't modify src or test files

**Examples:**
```
feat(auth): Add password reset functionality

Implement password reset flow with email verification
and secure token generation.

Closes #123
```

```
fix(classroom): Resolve video connection issues

Fix WebRTC connection failures when multiple users
join simultaneously by implementing connection queueing.

Fixes #456
```

### Testing

- Write unit tests for all new functionality
- Ensure all tests pass before submitting PR
- Aim for high test coverage
- Test edge cases and error conditions

```bash
# Run all tests
npm run test

# Run specific test file
npm run test path/to/test

# Run with coverage
npm run test:coverage
```

### Documentation

- Update README.md if needed
- Add JSDoc comments for complex functions
- Update Storybook stories for UI components
- Keep CHANGELOG.md updated

## Project Structure

Please familiarize yourself with the project structure in the README.md before contributing.

## Questions?

Feel free to open an issue with the `question` label or reach out to the maintainers.

## Recognition

Contributors will be recognized in our README.md and release notes.

Thank you for contributing to EduConnect!
