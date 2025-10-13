const mongoose = require("mongoose");
const User = require("../User");

describe("User Model", () => {
  test("should create a new user", async () => {
    const userData = {
      email: "test@example.com",
      password: "password123",
    };

    const user = new User(userData);
    await user.save();

    expect(user.email).toBe("test@example.com");
    expect(user.password).not.toBe("password123"); // Should be hashed
    expect(user._id).toBeDefined();
  });

  test("should hash password before saving", async () => {
    const userData = {
      email: "test@example.com",
      password: "password123",
    };

    const user = new User(userData);
    await user.save();

    expect(user.password).not.toBe("password123");
    expect(user.password.length).toBeGreaterThan(10); // bcrypt hash length
  });

  test("should not hash password if not modified", async () => {
    const userData = {
      email: "test@example.com",
      password: "password123",
    };

    const user = new User(userData);
    await user.save();
    const originalPassword = user.password;

    // Update non-password field
    user.email = "newemail@example.com";
    await user.save();

    expect(user.password).toBe(originalPassword);
  });

  test("should require email", async () => {
    const user = new User({ password: "password123" });

    await expect(user.save()).rejects.toThrow();
  });

  test("should require password", async () => {
    const user = new User({ email: "test@example.com" });

    await expect(user.save()).rejects.toThrow();
  });

  test("should have unique email", async () => {
    const userData = {
      email: "test@example.com",
      password: "password123",
    };

    await User.create(userData);

    const duplicateUser = new User(userData);
    await expect(duplicateUser.save()).rejects.toThrow();
  });
});
