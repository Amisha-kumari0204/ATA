// // Backend test setup
// const mongoose = require('mongoose');

// // Mock environment variables
// process.env.JWT_SECRET = 'test-secret';
// process.env.MONGO_URI = 'mongodb://localhost:27017/test-db';

// // Global test setup
// beforeAll(async () => {
//   // Connect to test database
//   if (mongoose.connection.readyState === 0) {
//     await mongoose.connect(process.env.MONGO_URI);
//   }
// });

// afterAll(async () => {
//   // Clean up database and close connection
//   await mongoose.connection.db.dropDatabase();
//   await mongoose.connection.close();
// });

// afterEach(async () => {
//   // Clean up collections after each test
//   const collections = mongoose.connection.collections;
//   for (const key in collections) {
//     const collection = collections[key];
//     await collection.deleteMany({});
//   }
// });
