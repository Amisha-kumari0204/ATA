// require('dotenv').config();
// const connectDB = require('./src/config/db');
// const app = require('./src/app');

// const PORT = process.env.PORT || 5000;

// connectDB().then(() => {
//   app.listen(PORT, () => console.log(`Server running on port ${PORT}`));
// });

const express = require('express');
const cors = require('cors'); // For handling Cross-Origin Resource Sharing
const app = express();
const port = process.env.PORT || 5000; // Set your desired port

// Middleware
app.use(cors()); // Enable CORS for all routes
app.use(express.json()); // Parse JSON request bodies

// Basic route
app.get('/', (req, res) => {
  res.send('Hello from the MERN backend (without MongoDB)!');
});

// Example API route (without database interaction)
app.get('/api/data', (req, res) => {
  const sampleData = {
    message: 'This is some sample data from the backend.',
    items: ['item1', 'item2', 'item3']
  };
  res.json(sampleData);
});

// Start the server
app.listen(port, () => {
  console.log(`Server is running on port: ${port}`);
});