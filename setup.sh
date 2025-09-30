#!/bin/bash

# MERN-Application-Template Monorepo Setup Script
# This script scaffolds a production-grade MCP (Monorepo Code Pattern) MERN stack,
# including backend (Express/Mongo), frontend (React), and sample unit tests.

set -e

echo "Scaffolding MERN-Application-Template..."

# Root structure
mkdir -p apps/backend/src/{config,controllers,models,routes,middleware,tests}
mkdir -p apps/frontend/public apps/frontend/src/{components,context,pages,api,tests}
mkdir -p packages/shared

# ---------- Root files ----------
cat > package.json << 'EOF'
{
  "name": "mern-application-template",
  "private": true,
  "workspaces": [
    "apps/*",
    "packages/*"
  ],
  "scripts": {
    "dev": "concurrently \"npm run dev --workspace=apps/backend\" \"npm run dev --workspace=apps/frontend\"",
    "lint": "eslint . --ext .js,.jsx,.ts,.tsx",
    "test": "jest"
  },
  "devDependencies": {
    "concurrently": "^8.2.0",
    "eslint": "^8.50.0",
    "jest": "^29.7.0"
  }
}
EOF

cat > .env.example << 'EOF'
NODE_ENV=development
EOF

cat > docker-compose.yml << 'EOF'
version: '3.8'
services:
  mongo:
    image: mongo:7
    restart: always
    ports:
      - 27017:27017
    environment:
      MONGO_INITDB_ROOT_USERNAME: root
      MONGO_INITDB_ROOT_PASSWORD: example
  backend:
    build: ./apps/backend
    ports:
      - "5000:5000"
    environment:
      - MONGO_URI=mongodb://mongo:27017/mern-db
      - JWT_SECRET=changeme
    depends_on:
      - mongo
    volumes:
      - ./apps/backend:/app
  frontend:
    build: ./apps/frontend
    ports:
      - "3000:3000"
    environment:
      - VITE_API_URL=http://localhost:5000/api
    depends_on:
      - backend
    volumes:
      - ./apps/frontend:/app
EOF

cat > README.md << 'EOF'
# MERN Application Template

Production-ready monorepo for scalable MERN apps, following MCP best practices.

## Structure

- apps/backend: Express API (Node.js, MongoDB)
- apps/frontend: React SPA
- packages/shared: (optional) Shared code

## Dev

npm install
npm run dev

## Docker

docker-compose up --build
EOF

# ---------- Backend ----------
cat > apps/backend/package.json << 'EOF'
{
  "name": "backend",
  "version": "1.0.0",
  "main": "server.js",
  "scripts": {
    "start": "node server.js",
    "dev": "nodemon server.js",
    "test": "jest"
  },
  "dependencies": {
    "bcrypt": "^5.1.0",
    "cors": "^2.8.5",
    "dotenv": "^16.3.1",
    "express": "^4.18.2",
    "jsonwebtoken": "^9.0.0",
    "mongoose": "^8.0.0",
    "morgan": "^1.10.0"
  },
  "devDependencies": {
    "jest": "^29.0.0",
    "nodemon": "^3.0.0",
    "supertest": "^6.3.0"
  }
}
EOF

cat > apps/backend/.env.example << 'EOF'
PORT=5000
MONGO_URI=mongodb://localhost:27017/mern-db
JWT_SECRET=your_jwt_secret
EOF

cat > apps/backend/Dockerfile << 'EOF'
FROM node:20-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
CMD ["npm", "run", "dev"]
EOF

cat > apps/backend/server.js << 'EOF'
require('dotenv').config();
const connectDB = require('./src/config/db');
const app = require('./src/app');

const PORT = process.env.PORT || 5000;

connectDB().then(() => {
  app.listen(PORT, () => console.log(`Server running on port ${PORT}`));
});
EOF

cat > apps/backend/src/app.js << 'EOF'
const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const userRoutes = require('./routes/userRoutes');
const { errorHandler } = require('./middleware/errorMiddleware');

const app = express();

app.use(cors());
app.use(express.json());
app.use(morgan('dev'));

app.use('/api/users', userRoutes);

app.use(errorHandler);

module.exports = app;
EOF

cat > apps/backend/src/config/db.js << 'EOF'
const mongoose = require('mongoose');

const connectDB = async () => {
  try {
    await mongoose.connect(process.env.MONGO_URI);
    console.log('MongoDB Connected');
  } catch (error) {
    console.error(error);
    process.exit(1);
  }
};

module.exports = connectDB;
EOF

cat > apps/backend/src/models/User.js << 'EOF'
const mongoose = require('mongoose');
const bcrypt = require('bcrypt');

const userSchema = new mongoose.Schema({
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true }
});

userSchema.pre('save', async function (next) {
  if (!this.isModified('password')) return next();
  this.password = await bcrypt.hash(this.password, 10);
  next();
});

module.exports = mongoose.model('User', userSchema);
EOF

cat > apps/backend/src/controllers/userController.js << 'EOF'
const User = require('../models/User');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcrypt');

exports.register = async (req, res) => {
  const { email, password } = req.body;
  try {
    const user = await User.create({ email, password });
    res.status(201).json({ email: user.email });
  } catch (e) {
    res.status(400).json({ error: e.message });
  }
};

exports.login = async (req, res) => {
  const { email, password } = req.body;
  const user = await User.findOne({ email });
  if (!user) return res.status(401).json({ error: 'Invalid credentials' });

  const match = await bcrypt.compare(password, user.password);
  if (!match) return res.status(401).json({ error: 'Invalid credentials' });

  const token = jwt.sign({ id: user._id }, process.env.JWT_SECRET, { expiresIn: '1d' });
  res.json({ token });
};
EOF

cat > apps/backend/src/routes/userRoutes.js << 'EOF'
const express = require('express');
const { register, login } = require('../controllers/userController');

const router = express.Router();

router.post('/register', register);
router.post('/login', login);

module.exports = router;
EOF

cat > apps/backend/src/middleware/errorMiddleware.js << 'EOF'
exports.errorHandler = (err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ message: err.message || 'Server Error' });
};
EOF

# --- Backend Test: User Auth ---
cat > apps/backend/src/tests/user.test.js << 'EOF'
const request = require('supertest');
const app = require('../app');
const mongoose = require('mongoose');
const User = require('../models/User');

beforeAll(async () => {
  await mongoose.connect(process.env.MONGO_URI || 'mongodb://localhost:27017/mern-db-test');
});
afterAll(async () => {
  await mongoose.connection.db.dropDatabase();
  await mongoose.disconnect();
});

describe('User Auth API', () => {
  it('should register a user', async () => {
    const res = await request(app)
      .post('/api/users/register')
      .send({ email: 'test@example.com', password: 'Password123' });
    expect(res.statusCode).toBe(201);
    expect(res.body).toHaveProperty('email', 'test@example.com');
  });

  it('should login a user', async () => {
    await User.create({ email: 'login@example.com', password: 'Password123' });
    const res = await request(app)
      .post('/api/users/login')
      .send({ email: 'login@example.com', password: 'Password123' });
    expect(res.statusCode).toBe(200);
    expect(res.body).toHaveProperty('token');
  });
});
EOF

# ---------- Frontend ----------
cat > apps/frontend/package.json << 'EOF'
{
  "name": "frontend",
  "version": "1.0.0",
  "private": true,
  "dependencies": {
    "axios": "^1.6.0",
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.21.0"
  },
  "devDependencies": {
    "@testing-library/react": "^14.0.0",
    "eslint": "^8.0.0",
    "jest": "^29.0.0",
    "prettier": "^3.0.0",
    "vite": "^5.2.0"
  },
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview",
    "test": "jest"
  }
}
EOF

cat > apps/frontend/.env.example << 'EOF'
VITE_API_URL=http://localhost:5000/api
EOF

cat > apps/frontend/Dockerfile << 'EOF'
FROM node:20-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
CMD ["npm", "run", "dev"]
EOF

cat > apps/frontend/public/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>MERN Application Template</title>
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/src/index.js"></script>
  </body>
</html>
EOF

cat > apps/frontend/vite.config.js << 'EOF'
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  server: {
    port: 3000
  }
});
EOF

cat > apps/frontend/src/index.js << 'EOF'
import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App';

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
EOF

cat > apps/frontend/src/App.jsx << 'EOF'
import { BrowserRouter, Routes, Route } from 'react-router-dom';
import Home from './pages/Home';
import Login from './pages/Login';
import Navbar from './components/Navbar';
import { AuthProvider } from './context/AuthContext';

function App() {
  return (
    <AuthProvider>
      <BrowserRouter>
        <Navbar />
        <Routes>
          <Route path="/" element={<Home />} />
          <Route path="/login" element={<Login />} />
        </Routes>
      </BrowserRouter>
    </AuthProvider>
  );
}

export default App;
EOF

cat > apps/frontend/src/context/AuthContext.jsx << 'EOF'
import { createContext, useState } from 'react';

export const AuthContext = createContext();

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(null);

  const login = (data) => setUser(data);
  const logout = () => setUser(null);

  return (
    <AuthContext.Provider value={{ user, login, logout }}>
      {children}
    </AuthContext.Provider>
  );
};
EOF

cat > apps/frontend/src/pages/Login.jsx << 'EOF'
import { useContext, useState } from 'react';
import { AuthContext } from '../context/AuthContext';
import axios from 'axios';

const Login = () => {
  const { login } = useContext(AuthContext);
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');

  const submitHandler = async (e) => {
    e.preventDefault();
    try {
      const res = await axios.post(\`\${import.meta.env.VITE_API_URL}/users/login\`, { email, password });
      login(res.data);
    } catch (err) {
      alert('Login failed');
    }
  };

  return (
    <form onSubmit={submitHandler}>
      <input type="email" value={email} onChange={e=>setEmail(e.target.value)} placeholder="Email" required />
      <input type="password" value={password} onChange={e=>setPassword(e.target.value)} placeholder="Password" required />
      <button type="submit">Login</button>
    </form>
  );
};
export default Login;
EOF

cat > apps/frontend/src/components/Navbar.jsx << 'EOF'
import { Link } from 'react-router-dom';

const Navbar = () => (
  <nav>
    <Link to="/">Home</Link> | <Link to="/login">Login</Link>
  </nav>
);

export default Navbar;
EOF

cat > apps/frontend/src/pages/Home.jsx << 'EOF'
const Home = () => <h1>Welcome to the MERN Application Template</h1>;

export default Home;
EOF

# --- Frontend Test: Smoke test for App ---
cat > apps/frontend/src/tests/App.test.jsx << 'EOF'
import { render, screen } from '@testing-library/react';
import App from '../App';

test('renders Home page', () => {
  render(<App />);
  expect(screen.getByText('Welcome to the MERN Application Template')).toBeInTheDocument();
});
EOF

echo "Scaffold complete. Next: npm install, npm run dev, docker-compose up --build"