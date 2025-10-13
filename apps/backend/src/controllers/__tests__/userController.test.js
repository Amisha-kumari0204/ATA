const request = require("supertest");
const app = require("../../app");
const User = require("../../models/User");

describe("User Controller", () => {
  describe("POST /api/users/register", () => {
    test("should register a new user", async () => {
      const userData = {
        email: "test@example.com",
        password: "password123",
      };

      const response = await request(app)
        .post("/api/users/register")
        .send(userData)
        .expect(201);

      expect(response.body).toHaveProperty("email", "test@example.com");
      expect(response.body).not.toHaveProperty("password");

      // Verify user was created in database
      const user = await User.findOne({ email: "test@example.com" });
      expect(user).toBeTruthy();
      expect(user.email).toBe("test@example.com");
    });

    test("should not register user with duplicate email", async () => {
      // Create first user
      await User.create({ email: "test@example.com", password: "password123" });

      const userData = {
        email: "test@example.com",
        password: "password456",
      };

      const response = await request(app)
        .post("/api/users/register")
        .send(userData)
        .expect(400);

      expect(response.body).toHaveProperty("error");
    });

    test("should require email and password", async () => {
      const response = await request(app)
        .post("/api/users/register")
        .send({})
        .expect(400);

      expect(response.body).toHaveProperty("error");
    });
  });

  describe("POST /api/users/login", () => {
    beforeEach(async () => {
      // Create a test user
      await User.create({ email: "test@example.com", password: "password123" });
    });

    test("should login with valid credentials", async () => {
      const loginData = {
        email: "test@example.com",
        password: "password123",
      };

      const response = await request(app)
        .post("/api/users/login")
        .send(loginData)
        .expect(200);

      expect(response.body).toHaveProperty("token");
    });

    test("should not login with invalid email", async () => {
      const loginData = {
        email: "wrong@example.com",
        password: "password123",
      };

      const response = await request(app)
        .post("/api/users/login")
        .send(loginData)
        .expect(401);

      expect(response.body).toHaveProperty("error", "Invalid credentials");
    });

    test("should not login with invalid password", async () => {
      const loginData = {
        email: "test@example.com",
        password: "wrongpassword",
      };

      const response = await request(app)
        .post("/api/users/login")
        .send(loginData)
        .expect(401);

      expect(response.body).toHaveProperty("error", "Invalid credentials");
    });
  });
});
