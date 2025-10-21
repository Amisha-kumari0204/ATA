const app = require('./src/app');

const port = process.env.PORT || 8080;

// Start the server
const server = app.listen(port, '0.0.0.0', () => {
    console.log(`Server is running on port ${port}`);
});

// Handle shutdown gracefully
process.on('SIGTERM', () => {
    console.log('SIGTERM signal received. Closing server...');
    server.close(() => {
        console.log('Server closed.');
        process.exit(0);
    });
});
