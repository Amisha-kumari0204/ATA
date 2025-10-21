const app = require('./src/app');

const port = process.env.PORT || 8080;

// Start the server
app.listen(port, '0.0.0.0', () => {
    console.log(`Server is running on port ${port}`);
});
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