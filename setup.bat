@echo off
REM MERN-Application-Template Monorepo Setup Script (Windows Batch)
REM This script scaffolds a production-grade MCP MERN stack including backend, frontend, and sample tests.

REM Create directory structure
mkdir apps\backend\src\config
mkdir apps\backend\src\controllers
mkdir apps\backend\src\models
mkdir apps\backend\src\routes
mkdir apps\backend\src\middleware
mkdir apps\backend\src\tests
mkdir apps\frontend\public
mkdir apps\frontend\src\components
mkdir apps\frontend\src\context
mkdir apps\frontend\src\pages
mkdir apps\frontend\src\api
mkdir apps\frontend\src\tests
mkdir packages\shared

REM ===== Root files =====
echo {^
  "name": "mern-application-template",^
  "private": true,^
  "workspaces": [^
    "apps/*",^
    "packages/*"^
  ],^
  "scripts": {^
    "dev": "concurrently \"npm run dev --workspace=apps/backend\" \"npm run dev --workspace=apps/frontend\"",^
    "lint": "eslint . --ext .js,.jsx,.ts,.tsx",^
    "test": "jest"^
  },^
  "devDependencies": {^
    "concurrently": "^8.2.0",^
    "eslint": "^8.50.0",^
    "jest": "^29.7.0"^
  }^
} > package.json

echo NODE_ENV=development > .env.example

echo version: '3.8'
echo services:
echo.  mongo:
echo.    image: mongo:7
echo.    restart: always
echo.    ports:
echo.      - 27017:27017
echo.    environment:
echo.      MONGO_INITDB_ROOT_USERNAME: root
echo.      MONGO_INITDB_ROOT_PASSWORD: example
echo.  backend:
echo.    build: ./apps/backend
echo.    ports:
echo.      - "5000:5000"
echo.    environment:
echo.      - MONGO_URI=mongodb://mongo:27017/mern-db
echo.      - JWT_SECRET=changeme
echo.    depends_on:
echo.      - mongo
echo.    volumes:
echo.      - ./apps/backend:/app
echo.  frontend:
echo.    build: ./apps/frontend
echo.    ports:
echo.      - "3000:3000"
echo.    environment:
echo.      - VITE_API_URL=http://localhost:5000/api
echo.    depends_on:
echo.      - backend
echo.    volumes:
echo.      - ./apps/frontend:/app > docker-compose.yml

REM README.md (escaped for batch, might require manual correction for multi-line markdown)
echo # MERN Application Template> README.md
echo Production-ready monorepo for scalable MERN apps, following MCP best practices.>> README.md

REM ===== Backend files =====
echo {^
  "name": "backend",^
  "version": "1.0.0",^
  "main": "server.js",^
  "scripts": {^
    "start": "node server.js",^
    "dev": "nodemon server.js",^
    "test": "jest"^
  },^
  "dependencies": {^
    "bcrypt": "^5.1.0",^
    "cors": "^2.8.5",^
    "dotenv": "^16.3.1",^
    "express": "^4.18.2",^
    "jsonwebtoken": "^9.0.0",^
    "mongoose": "^8.0.0",^
    "morgan": "^1.10.0"^
  },^
  "devDependencies": {^
    "jest": "^29.0.0",^
    "nodemon": "^3.0.0",^
    "supertest": "^6.3.0"^
  }^
} > apps\backend\package.json

echo PORT=5000 > apps\backend\.env.example
echo MONGO_URI=mongodb://localhost:27017/mern-db >> apps\backend\.env.example
echo JWT_SECRET=your_jwt_secret >> apps\backend\.env.example

echo FROM node:20-alpine > apps\backend\Dockerfile
echo WORKDIR /app >> apps\backend\Dockerfile
echo COPY package*.json ./ >> apps\backend\Dockerfile
echo RUN npm install >> apps\backend\Dockerfile
echo COPY . . >> apps\backend\Dockerfile
echo CMD ["npm", "run", "dev"] >> apps\backend\Dockerfile

REM server.js
echo require('dotenv').config();> apps\backend\server.js
echo const connectDB = require('./src/config/db');>> apps\backend\server.js
echo const app = require('./src/app');>> apps\backend\server.js
echo.>> apps\backend\server.js
echo const PORT = process.env.PORT ^|^| 5000;>> apps\backend\server.js
echo.>> apps\backend\server.js
echo connectDB().then(() => {>> apps\backend\server.js
echo.  app.listen(PORT, () => console.log(`Server running on port ${PORT}`));>> apps\backend\server.js
echo });>> apps\backend\server.js

REM src/app.js
echo const express = require('express');> apps\backend\src\app.js
echo const cors = require('cors');>> apps\backend\src\app.js
echo const morgan = require('morgan');>> apps\backend\src\app.js
echo const userRoutes = require('./routes/userRoutes');>> apps\backend\src\app.js
echo const { errorHandler } = require('./middleware/errorMiddleware');>> apps\backend\src\app.js
echo.>> apps\backend\src\app.js
echo const app = express();>> apps\backend\src\app.js
echo.>> apps\backend\src\app.js
echo app.use(cors());>> apps\backend\src\app.js
echo app.use(express.json());>> apps\backend\src\app.js
echo app.use(morgan('dev'));>> apps\backend\src\app.js
echo.>> apps\backend\src\app.js
echo app.use('/api/users', userRoutes);>> apps\backend\src\app.js
echo.>> apps\backend\src\app.js
echo app.use(errorHandler);>> apps\backend\src\app.js
echo.>> apps\backend\src\app.js
echo module.exports = app;>> apps\backend\src\app.js

REM src/config/db.js
echo const mongoose = require('mongoose');> apps\backend\src\config\db.js
echo.>> apps\backend\src\config\db.js
echo const connectDB = async () => {>> apps\backend\src\config\db.js
echo.  try {>> apps\backend\src\config\db.js
echo.    await mongoose.connect(process.env.MONGO_URI);>> apps\backend\src\config\db.js
echo.    console.log('MongoDB Connected');>> apps\backend\src\config\db.js
echo.  } catch (error) {>> apps\backend\src\config\db.js
echo.    console.error(error);>> apps\backend\src\config\db.js
echo.    process.exit(1);>> apps\backend\src\config\db.js
echo.  }>> apps\backend\src\config\db.js
echo };>> apps\backend\src\config\db.js
echo.>> apps\backend\src\config\db.js
echo module.exports = connectDB;>> apps\backend\src\config\db.js

REM src/models/User.js
echo const mongoose = require('mongoose');> apps\backend\src\models\User.js
echo const bcrypt = require('bcrypt');>> apps\backend\src\models\User.js
echo.>> apps\backend\src\models\User.js
echo const userSchema = new mongoose.Schema({>> apps\backend\src\models\User.js
echo.  email: { type: String, required: true, unique: true },>> apps\backend\src\models\User.js
echo.  password: { type: String, required: true }>> apps\backend\src\models\User.js
echo });>> apps\backend\src\models\User.js
echo.>> apps\backend\src\models\User.js
echo userSchema.pre('save', async function (next) {>> apps\backend\src\models\User.js
echo.  if (!this.isModified('password')) return next();>> apps\backend\src\models\User.js
echo.  this.password = await bcrypt.hash(this.password, 10);>> apps\backend\src\models\User.js
echo.  next();>> apps\backend\src\models\User.js
echo });>> apps\backend\src\models\User.js
echo.>> apps\backend\src\models\User.js
echo module.exports = mongoose.model('User', userSchema);>> apps\backend\src\models\User.js

REM src/controllers/userController.js
echo const User = require('../models/User');> apps\backend\src\controllers\userController.js
echo const jwt = require('jsonwebtoken');>> apps\backend\src\controllers\userController.js
echo const bcrypt = require('bcrypt');>> apps\backend\src\controllers\userController.js
echo.>> apps\backend\src\controllers\userController.js
echo exports.register = async (req, res) => {>> apps\backend\src\controllers\userController.js
echo.  const { email, password } = req.body;>> apps\backend\src\controllers\userController.js
echo.  try {>> apps\backend\src\controllers\userController.js
echo.    const user = await User.create({ email, password });>> apps\backend\src\controllers\userController.js
echo.    res.status(201).json({ email: user.email });>> apps\backend\src\controllers\userController.js
echo.  } catch (e) {>> apps\backend\src\controllers\userController.js
echo.    res.status(400).json({ error: e.message });>> apps\backend\src\controllers\userController.js
echo.  }>> apps\backend\src\controllers\userController.js
echo };>> apps\backend\src\controllers\userController.js
echo.>> apps\backend\src\controllers\userController.js
echo exports.login = async (req, res) => {>> apps\backend\src\controllers\userController.js
echo.  const { email, password } = req.body;>> apps\backend\src\controllers\userController.js
echo.  const user = await User.findOne({ email });>> apps\backend\src\controllers\userController.js
echo.  if (!user) return res.status(401).json({ error: 'Invalid credentials' });>> apps\backend\src\controllers\userController.js
echo.>> apps\backend\src\controllers\userController.js
echo.  const match = await bcrypt.compare(password, user.password);>> apps\backend\src\controllers\userController.js
echo.  if (!match) return res.status(401).json({ error: 'Invalid credentials' });>> apps\backend\src\controllers\userController.js
echo.>> apps\backend\src\controllers\userController.js
echo.  const token = jwt.sign({ id: user._id }, process.env.JWT_SECRET, { expiresIn: '1d' });>> apps\backend\src\controllers\userController.js
echo.  res.json({ token });>> apps\backend\src\controllers\userController.js
echo };>> apps\backend\src\controllers\userController.js

REM src/routes/userRoutes.js
echo const express = require('express');> apps\backend\src\routes\userRoutes.js
echo const { register, login } = require('../controllers/userController');>> apps\backend\src\routes\userRoutes.js
echo.>> apps\backend\src\routes\userRoutes.js
echo const router = express.Router();>> apps\backend\src\routes\userRoutes.js
echo.>> apps\backend\src\routes\userRoutes.js
echo router.post('/register', register);>> apps\backend\src\routes\userRoutes.js
echo router.post('/login', login);>> apps\backend\src\routes\userRoutes.js
echo.>> apps\backend\src\routes\userRoutes.js
echo module.exports = router;>> apps\backend\src\routes\userRoutes.js

REM src/middleware/errorMiddleware.js
echo exports.errorHandler = (err, req, res, next) => {> apps\backend\src\middleware\errorMiddleware.js
echo.  console.error(err.stack);>> apps\backend\src\middleware\errorMiddleware.js
echo.  res.status(500).json({ message: err.message || 'Server Error' });>> apps\backend\src\middleware\errorMiddleware.js
echo };>> apps\backend\src\middleware\errorMiddleware.js

REM src/tests/user.test.js
echo const request = require('supertest');> apps\backend\src\tests\user.test.js
echo const app = require('../app');>> apps\backend\src\tests\user.test.js
echo const mongoose = require('mongoose');>> apps\backend\src\tests\user.test.js
echo const User = require('../models/User');>> apps\backend\src\tests\user.test.js
echo.>> apps\backend\src\tests\user.test.js
echo beforeAll(async () => {>> apps\backend\src\tests\user.test.js
echo.  await mongoose.connect(process.env.MONGO_URI || 'mongodb://localhost:27017/mern-db-test');>> apps\backend\src\tests\user.test.js
echo });>> apps\backend\src\tests\user.test.js
echo afterAll(async () => {>> apps\backend\src\tests\user.test.js
echo.  await mongoose.connection.db.dropDatabase();>> apps\backend\src\tests\user.test.js
echo.  await mongoose.disconnect();>> apps\backend\src\tests\user.test.js
echo });>> apps\backend\src\tests\user.test.js
echo.>> apps\backend\src\tests\user.test.js
echo describe('User Auth API', () => {>> apps\backend\src\tests\user.test.js
echo.  it('should register a user', async () => {>> apps\backend\src\tests\user.test.js
echo.    const res = await request(app)^
      .post('/api/users/register')^
      .send({ email: 'test@example.com', password: 'Password123' });>> apps\backend\src\tests\user.test.js
echo.    expect(res.statusCode).toBe(201);>> apps\backend\src\tests\user.test.js
echo.    expect(res.body).toHaveProperty('email', 'test@example.com');>> apps\backend\src\tests\user.test.js
echo.  });>> apps\backend\src\tests\user.test.js
echo.>> apps\backend\src\tests\user.test.js
echo.  it('should login a user', async () => {>> apps\backend\src\tests\user.test.js
echo.    await User.create({ email: 'login@example.com', password: 'Password123' });>> apps\backend\src\tests\user.test.js
echo.    const res = await request(app)^
      .post('/api/users/login')^
      .send({ email: 'login@example.com', password: 'Password123' });>> apps\backend\src\tests\user.test.js
echo.    expect(res.statusCode).toBe(200);>> apps\backend\src\tests\user.test.js
echo.    expect(res.body).toHaveProperty('token');>> apps\backend\src\tests\user.test.js
echo.  });>> apps\backend\src\tests\user.test.js
echo });>> apps\backend\src\tests\user.test.js

REM ===== Frontend files =====
echo {^
  "name": "frontend",^
  "version": "1.0.0",^
  "private": true,^
  "dependencies": {^
    "axios": "^1.6.0",^
    "react": "^18.2.0",^
    "react-dom": "^18.2.0",^
    "react-router-dom": "^6.21.0"^
  },^
  "devDependencies": {^
    "@testing-library/react": "^14.0.0",^
    "eslint": "^8.0.0",^
    "jest": "^29.0.0",^
    "prettier": "^3.0.0",^
    "vite": "^5.2.0"^
  },^
  "scripts": {^
    "dev": "vite",^
    "build": "vite build",^
    "preview": "vite preview",^
    "test": "jest"^
  }^
} > apps\frontend\package.json

echo VITE_API_URL=http://localhost:5000/api > apps\frontend\.env.example

echo FROM node:20-alpine > apps\frontend\Dockerfile
echo WORKDIR /app >> apps\frontend\Dockerfile
echo COPY package*.json ./ >> apps\frontend\Dockerfile
echo RUN npm install >> apps\frontend\Dockerfile
echo COPY . . >> apps\frontend\Dockerfile
echo CMD ["npm", "run", "dev"] >> apps\frontend\Dockerfile

REM public/index.html
echo ^<^!DOCTYPE html^> > apps\frontend\public\index.html
echo ^<html lang="en"^> >> apps\frontend\public\index.html
echo   ^<head^> >> apps\frontend\public\index.html
echo     ^<meta charset="UTF-8" /^> >> apps\frontend\public\index.html
echo     ^<meta name="viewport" content="width=device-width, initial-scale=1.0"/^> >> apps\frontend\public\index.html
echo     ^<title^>MERN Application Template^</title^> >> apps\frontend\public\index.html
echo   ^</head^> >> apps\frontend\public\index.html
echo   ^<body^> >> apps\frontend\public\index.html
echo     ^<div id="root"^>^</div^> >> apps\frontend\public\index.html
echo     ^<script type="module" src="/src/index.js"^>^</script^> >> apps\frontend\public\index.html
echo   ^</body^> >> apps\frontend\public\index.html
echo ^</html^> >> apps\frontend\public\index.html

REM vite.config.js
echo import { defineConfig } from 'vite';> apps\frontend\vite.config.js
echo import react from '@vitejs/plugin-react';>> apps\frontend\vite.config.js
echo.>> apps\frontend\vite.config.js
echo export default defineConfig({>> apps\frontend\vite.config.js
echo.  plugins: [react()],>> apps\frontend\vite.config.js
echo.  server: {>> apps\frontend\vite.config.js
echo.    port: 3000>> apps\frontend\vite.config.js
echo.  }>> apps\frontend\vite.config.js
echo });>> apps\frontend\vite.config.js

REM src/index.js
echo import React from 'react';> apps\frontend\src\index.js
echo import ReactDOM from 'react-dom/client';>> apps\frontend\src\index.js
echo import App from './App';>> apps\frontend\src\index.js
echo.>> apps\frontend\src\index.js
echo ReactDOM.createRoot(document.getElementById('root')).render^(>> apps\frontend\src\index.js
echo.  ^<React.StrictMode^>^
    ^<App /^>^
  ^</React.StrictMode^>
^);>> apps\frontend\src\index.js

REM src/App.jsx
echo import { BrowserRouter, Routes, Route } from 'react-router-dom';> apps\frontend\src\App.jsx
echo import Home from './pages/Home';>> apps\frontend\src\App.jsx
echo import Login from './pages/Login';>> apps\frontend\src\App.jsx
echo import Navbar from './components/Navbar';>> apps\frontend\src\App.jsx
echo import { AuthProvider } from './context/AuthContext';>> apps\frontend\src\App.jsx
echo.>> apps\frontend\src\App.jsx
echo function App() {>> apps\frontend\src\App.jsx
echo.  return (>> apps\frontend\src\App.jsx
echo.    ^<AuthProvider^>^
      ^<BrowserRouter^>^
        ^<Navbar /^>^
        ^<Routes^>^
          ^<Route path="/" element={^<Home /^>} /^>^
          ^<Route path="/login" element={^<Login /^>} /^>^
        ^</Routes^>^
      ^</BrowserRouter^>^
    ^</AuthProvider^>
  );
}
export default App;>> apps\frontend\src\App.jsx

REM src/context/AuthContext.jsx
echo import { createContext, useState } from 'react';> apps\frontend\src\context\AuthContext.jsx
echo.>> apps\frontend\src\context\AuthContext.jsx
echo export const AuthContext = createContext();>> apps\frontend\src\context\AuthContext.jsx
echo.>> apps\frontend\src\context\AuthContext.jsx
echo export const AuthProvider = ({ children }) => {>> apps\frontend\src\context\AuthContext.jsx
echo.  const [user, setUser] = useState(null);>> apps\frontend\src\context\AuthContext.jsx
echo.>> apps\frontend\src\context\AuthContext.jsx
echo.  const login = (data) => setUser(data);>> apps\frontend\src\context\AuthContext.jsx
echo.  const logout = () => setUser(null);>> apps\frontend\src\context\AuthContext.jsx
echo.  return (>> apps\frontend\src\context\AuthContext.jsx
echo.    ^<AuthContext.Provider value={{ user, login, logout }}^> >> apps\frontend\src\context\AuthContext.jsx
echo.      {children}>> apps\frontend\src\context\AuthContext.jsx
echo.    ^</AuthContext.Provider^> >> apps\frontend\src\context\AuthContext.jsx
echo.  );>> apps\frontend\src\context\AuthContext.jsx
echo };>> apps\frontend\src\context\AuthContext.jsx

REM src/pages/Login.jsx
echo import { useContext, useState } from 'react';> apps\frontend\src\pages\Login.jsx
echo import { AuthContext } from '../context/AuthContext';>> apps\frontend\src\pages\Login.jsx
echo import axios from 'axios';>> apps\frontend\src\pages\Login.jsx
echo.>> apps\frontend\src\pages\Login.jsx
echo const Login = () => {>> apps\frontend\src\pages\Login.jsx
echo.  const { login } = useContext(AuthContext);>> apps\frontend\src\pages\Login.jsx
echo.  const [email, setEmail] = useState('');>> apps\frontend\src\pages\Login.jsx
echo.  const [password, setPassword] = useState('');>> apps\frontend\src\pages\Login.jsx
echo.  const submitHandler = async (e) => {>> apps\frontend\src\pages\Login.jsx
echo.    e.preventDefault();>> apps\frontend\src\pages\Login.jsx
echo.    try {>> apps\frontend\src\pages\Login.jsx
echo.      const res = await axios.post(`${import.meta.env.VITE_API_URL}/users/login`, { email, password });>> apps\frontend\src\pages\Login.jsx
echo.      login(res.data);>> apps\frontend\src\pages\Login.jsx
echo.    } catch (err) {>> apps\frontend\src\pages\Login.jsx
echo.      alert('Login failed');>> apps\frontend\src\pages\Login.jsx
echo.    }>> apps\frontend\src\pages\Login.jsx
echo.  };>> apps\frontend\src\pages\Login.jsx
echo.  return (>> apps\frontend\src\pages\Login.jsx
echo.    ^<form onSubmit={submitHandler}^>^
      ^<input type="email" value={email} onChange={e => setEmail(e.target.value)} placeholder="Email" required /^>^
      ^<input type="password" value={password} onChange={e => setPassword(e.target.value)} placeholder="Password" required /^>^
      ^<button type="submit"^>Login^</button^>
    ^</form^>
  );
};
export default Login;>> apps\frontend\src\pages\Login.jsx

REM src/components/Navbar.jsx
echo import { Link } from 'react-router-dom';> apps\frontend\src\components\Navbar.jsx
echo.>> apps\frontend\src\components\Navbar.jsx
echo const Navbar = () => (>> apps\frontend\src\components\Navbar.jsx
echo.  ^<nav^>^
    ^<Link to="/"^>Home^</Link^> | ^<Link to="/login"^>Login^</Link^>
  ^</nav^>
);
export default Navbar;>> apps\frontend\src\components\Navbar.jsx

REM src/pages/Home.jsx
echo const Home = () => ^<h1^>Welcome to the MERN Application Template^</h1^>;
export default Home;> apps\frontend\src\pages\Home.jsx

REM src/tests/App.test.jsx
echo import { render, screen } from '@testing-library/react';> apps\frontend\src\tests\App.test.jsx
echo import App from '../App';>> apps\frontend\src\tests\App.test.jsx
echo.>> apps\frontend\src\tests\App.test.jsx
echo test('renders Home page', () => {>> apps\frontend\src\tests\App.test.jsx
echo.  render(<App />);>> apps\frontend\src\tests\App.test.jsx
echo.  expect(screen.getByText('Welcome to the MERN Application Template')).toBeInTheDocument();>> apps\frontend\src\tests\App.test.jsx
echo });>> apps\frontend\src\tests\App.test.jsx

echo All scaffolding complete. Now run "npm install" at the root to install dependencies.