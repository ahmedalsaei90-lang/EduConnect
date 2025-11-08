# EduConnect

> Comprehensive K-12 educational platform with micro-frontend architecture and real-time collaboration

[![TypeScript](https://img.shields.io/badge/TypeScript-5.6-blue)](https://www.typescriptlang.org/)
[![React](https://img.shields.io/badge/React-18.3-61dafb)](https://reactjs.org/)
[![Vite](https://img.shields.io/badge/Vite-5.4-646cff)](https://vitejs.dev/)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Development](#development)
- [Building](#building)
- [Testing](#testing)
- [Deployment](#deployment)
- [Project Structure](#project-structure)
- [Contributing](#contributing)
- [License](#license)

## 🎯 Overview

**EduConnect** is a modern, full-featured Learning Management System (LMS) designed for K-12 education. Built with a micro-frontend architecture, it provides a scalable, maintainable platform for educational institutions with features including classroom management, assignments, resource libraries, real-time video conferencing, analytics, and more.

## ✨ Features

### Core Features
- 🏫 **Classroom Management** - Organize and manage virtual classrooms
- 📚 **Resource Library** - AI-powered semantic search with pgvector
- 📝 **Assignments & Grading** - Complete assignment lifecycle management
- 📊 **Analytics & Reporting** - Comprehensive learning analytics
- 💬 **Discussion Forums** - Threaded discussions with AI moderation
- 📅 **Calendar System** - Multi-calendar support with integrations
- 🎥 **Video Conferencing** - Real-time audio/video via Agora RTC
- 🔐 **Authentication** - Secure auth with Supabase
- 🌐 **Multi-tenancy** - Support for multiple schools/organizations
- 📱 **Progressive Web App** - Offline-first with service workers

### Technical Features
- 🏗️ **Micro-frontend Architecture** - Module Federation
- ⚡ **Real-time Collaboration** - WebSocket and WebRTC
- 🎨 **Modern UI/UX** - Tailwind CSS with Headless UI
- 🔍 **AI-Powered Search** - Vector embeddings for semantic search
- 🛡️ **Security Features** - Content filtering, threat detection
- 🚀 **Performance Optimized** - Code splitting, lazy loading
- ♿ **Accessibility** - WCAG compliant components

## 🏗️ Architecture

EduConnect uses a **micro-frontend architecture** with Module Federation:

```
┌─────────────────────────────────────────┐
│         Host Application (Port 3000)     │
│   - Shell/Layout                         │
│   - Shared State (Redux)                 │
│   - Supabase Client                      │
└───────────────┬─────────────────────────┘
                │
        ┌───────┴───────┐
        │               │
┌───────▼──────┐ ┌─────▼────────┐
│ Auth (3001)   │ │ Dashboard    │
│               │ │ (3002)       │
└───────────────┘ └──────────────┘
        │               │
┌───────▼──────┐ ┌─────▼────────┐
│ Classroom     │ │ Assignments  │
│ (3003)        │ │ (3004)       │
└───────────────┘ └──────────────┘
        │               │
┌───────▼──────┐ ┌─────▼────────┐
│ Resources     │ │ Analytics    │
│ (3005)        │ │ (3006)       │
└───────────────┘ └──────────────┘
```

### Shared Dependencies
- React, React DOM, React Router
- Redux Toolkit
- Supabase Client
- Headless UI, Heroicons

## 🛠️ Tech Stack

### Frontend
- **Framework**: React 18.3 + TypeScript
- **Build Tool**: Vite 5.4 + SWC
- **Styling**: Tailwind CSS 3.4
- **State Management**: Redux Toolkit
- **Routing**: React Router v6
- **UI Components**: Headless UI, Heroicons
- **Forms**: React Hook Form + Zod
- **Animation**: Framer Motion

### Backend & Database
- **BaaS**: Supabase
  - PostgreSQL with pgvector extension
  - Row Level Security (RLS)
  - Real-time subscriptions
  - Authentication & Storage

### Real-time Features
- **Video/Audio**: Agora RTC SDK
- **WebSocket**: Phoenix Channels
- **WebRTC**: Peer-to-peer communication

### Development Tools
- **Testing**: Vitest, Playwright, Testing Library
- **Code Quality**: ESLint, Prettier, TypeScript
- **Git Hooks**: Husky, lint-staged
- **Documentation**: Storybook

## 📋 Prerequisites

- **Node.js**: >= 18.0.0
- **npm**: >= 9.0.0
- **Git**: Latest version
- **Supabase Account**: For database and authentication

## 🚀 Installation

### 1. Clone the repository

```bash
git clone https://github.com/yourusername/educonnect.git
cd educonnect
```

### 2. Install dependencies

```bash
npm install
```

### 3. Environment Setup

Copy the example environment file and configure it:

```bash
cp .env.example .env.local
```

Edit `.env.local` with your Supabase credentials:

```env
VITE_SUPABASE_URL=your_supabase_project_url
VITE_SUPABASE_ANON_KEY=your_supabase_anon_key
VITE_SUPABASE_SERVICE_ROLE_KEY=your_supabase_service_role_key
VITE_API_URL=http://localhost:3000/api
VITE_APP_VERSION=1.0.0
```

### 4. Database Setup

Run the SQL migrations to set up your Supabase database:

```bash
# Apply database schemas
npm run db:migrate

# (Optional) Seed with sample data
npm run db:seed
```

## 💻 Development

### Start Development Server

#### Start all micro-frontends concurrently:
```bash
npm run dev:all
```

#### Or start individual modules:
```bash
npm run dev          # Host app (port 3000)
npm run dev:auth     # Auth module (port 3001)
npm run dev:dashboard # Dashboard module (port 3002)
npm run dev:classroom # Classroom module (port 3003)
npm run dev:assignments # Assignments module (port 3004)
npm run dev:resources # Resources module (port 3005)
npm run dev:analytics # Analytics module (port 3006)
```

The application will be available at:
- **Host App**: http://localhost:3000
- **Auth Module**: http://localhost:3001
- **Dashboard**: http://localhost:3002
- And so on...

### Code Quality

```bash
# Type checking
npm run type-check

# Linting
npm run lint

# Fix linting issues
npm run lint:fix

# Format code
npm run format
```

### Storybook

```bash
npm run storybook
```

## 🏗️ Building

### Build for Production

```bash
# Build all modules
npm run build:all

# Or build individually
npm run build              # Host app
npm run build:auth         # Auth module
npm run build:dashboard    # Dashboard module
# ... etc
```

### Build with Bundle Analysis

```bash
npm run build:analyze
```

### Preview Production Build

```bash
npm run preview
```

## 🧪 Testing

### Unit Tests

```bash
# Run unit tests
npm run test:unit

# Run tests in watch mode
npm run test:watch

# Run with coverage
npm run test:coverage
```

### Integration Tests

```bash
npm run test:integration
```

### End-to-End Tests

```bash
# Run E2E tests
npm run test:e2e

# Run E2E tests with UI
npm run test:e2e:ui
```

### Test Coverage

```bash
npm run test:coverage
```

Coverage reports will be generated in the `coverage/` directory.

## 🚀 Deployment

### Prerequisites for Deployment

1. Build the project for production
2. Ensure environment variables are set
3. Database migrations are applied
4. Static assets are uploaded (if using CDN)

### Deployment Platforms

#### Vercel (Recommended)

```bash
# Install Vercel CLI
npm i -g vercel

# Deploy
vercel
```

#### Netlify

```bash
# Install Netlify CLI
npm i -g netlify-cli

# Deploy
netlify deploy --prod
```

#### Docker

```dockerfile
# Dockerfile will be created in Phase 7
```

### Environment Variables for Production

Make sure to set these in your deployment platform:

- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`
- `VITE_API_URL`
- `VITE_APP_VERSION`

**Note**: Never expose `VITE_SUPABASE_SERVICE_ROLE_KEY` in production frontend!

## 📁 Project Structure

```
educonnect/
├── .github/                # GitHub workflows (CI/CD)
├── .vscode/                # VS Code settings
├── public/                 # Static assets
│   ├── manifest.webmanifest
│   └── robots.txt
├── scripts/                # Build and utility scripts
├── src/
│   ├── api/                # API client and services
│   ├── assets/             # Images, fonts, etc.
│   ├── components/         # Shared React components
│   │   ├── common/         # Reusable UI components
│   │   └── layout/         # Layout components
│   ├── config/             # App configuration
│   ├── database/           # SQL schemas and migrations
│   ├── features/           # Feature-based modules
│   ├── hooks/              # Custom React hooks
│   ├── lib/                # Third-party integrations
│   │   └── supabase.ts     # Supabase client
│   ├── modules/            # Micro-frontend modules
│   │   ├── auth/           # Authentication module
│   │   ├── dashboard/      # Dashboard module
│   │   ├── classroom/      # Classroom module
│   │   ├── assignments/    # Assignments module
│   │   ├── resources/      # Resources module
│   │   └── analytics/      # Analytics module
│   ├── store/              # Redux store
│   │   ├── slices/         # Redux slices
│   │   └── index.ts        # Store configuration
│   ├── styles/             # Global styles
│   │   └── index.css       # Main CSS file
│   ├── types/              # TypeScript types
│   ├── utils/              # Utility functions
│   ├── App.tsx             # Main App component
│   ├── main.tsx            # Entry point
│   └── vite-env.d.ts       # Vite type declarations
├── .editorconfig           # Editor configuration
├── .env.example            # Environment variables template
├── .env.local              # Local environment variables (gitignored)
├── .eslintrc.cjs           # ESLint configuration
├── .gitattributes          # Git attributes
├── .gitignore              # Git ignore rules
├── .prettierrc             # Prettier configuration
├── index.html              # HTML entry point
├── package.json            # Dependencies and scripts
├── postcss.config.js       # PostCSS configuration
├── README.md               # This file
├── tailwind.config.js      # Tailwind CSS configuration
├── tsconfig.json           # TypeScript configuration
├── tsconfig.node.json      # TypeScript config for Node
└── vite.config.ts          # Vite configuration
```

## 🤝 Contributing

We welcome contributions! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'feat: Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Commit Convention

We use [Conventional Commits](https://www.conventionalcommits.org/):

- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting)
- `refactor`: Code refactoring
- `perf`: Performance improvements
- `test`: Adding or updating tests
- `build`: Build system changes
- `ci`: CI configuration changes
- `chore`: Other changes

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [React](https://reactjs.org/)
- [Vite](https://vitejs.dev/)
- [Supabase](https://supabase.com/)
- [Tailwind CSS](https://tailwindcss.com/)
- [Agora RTC](https://www.agora.io/)

## 📧 Contact

For questions or support, please open an issue or contact the maintainers.

---

**Built with ❤️ for education**
