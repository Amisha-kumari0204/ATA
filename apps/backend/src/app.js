const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const userRoutes = require('./routes/userRoutes');
const { errorHandler } = require('./middleware/errorMiddleware');

const app = express();

// Enable CORS for all routes with specific configuration
app.use(cors({
    origin: '*', // Be more restrictive in production
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization']
}));

app.use(express.json());
app.use(morgan('dev'));

// Root route for health check
app.get('/', (req, res) => {
    res.json({ 
        status: 'ok',
        message: 'GGLife Application Backend API is running'
    });
});

// Example API route
app.get('/api/data', (req, res) => {
    const sampleData = {
        message: 'This is some sample data from the backend.',
        items: ['item1', 'item2', 'item3']
    };
    res.json(sampleData);
});

// User routes
app.use('/api/users', userRoutes);

// Error handling middleware should be last
app.use(errorHandler);

module.exports = app;