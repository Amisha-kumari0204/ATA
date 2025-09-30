# MERN Application Template

A production-ready monorepo template for scalable MERN apps, following best practices and the Monorepo Code Pattern (MCP).

## Tech Stack

- **Backend**: Node.js, Express.js, MongoDB, JWT Auth
- **Frontend**: React, React Router, Axios, Context API
- **Dev Tools**: Docker, Jest, ESLint, Prettier, Workspaces

## Structure

```
apps/
  backend/     # Express API
  frontend/    # React SPA
packages/
  shared/      # (Optional) Shared code/utilities
```

## Getting Started

1. Clone and install

   ```bash
   git clone https://github.com/Keyjavi-LLC/MERN-Application-Template.git
   cd MERN-Application-Template
   npm install
   ```

2. Copy `.env.example` files in `apps/backend` and `apps/frontend` to `.env` and fill secrets.

3. For local dev:

   ```bash
   npm run dev
   ```

4. For Docker:

   ```bash
   docker-compose up --build
   ```

## Folder Details

- **apps/backend**: Express REST API with MongoDB, JWT, and user auth.
- **apps/frontend**: React SPA, Context-based auth, hooks, routing.
- **packages/shared**: (Optional) Share types, utils, etc. between backend and frontend.

## Packaging

**For Bash**:
   ## USAGES:
   1. Save this as setup.sh at your project root.
   2. Run:
   
      ```bash
      
   
## Deployment

- Use Docker for full-stack deployment.
- Or deploy `apps/frontend` to Vercel/Netlify and `apps/backend` to Heroku/Render.

> PRs and issues welcome!
