import { render, screen } from "@testing-library/react";
import { useContext } from "react";
import { AuthProvider } from "../AuthContext";

// Test component to access context
const TestComponent = () => {
  const { user, login, logout } = useContext(AuthProvider);

  return (
    <div>
      <div data-testid="user">{user ? user.email : "No user"}</div>
      <button onClick={() => login({ email: "test@example.com" })}>
        Login
      </button>
      <button onClick={logout}>Logout</button>
    </div>
  );
};

describe("AuthContext", () => {
  test("provides initial user state as null", () => {
    render(
      <AuthProvider>
        <TestComponent />
      </AuthProvider>
    );

    expect(screen.getByTestId("user")).toHaveTextContent("No user");
  });

  test("login function updates user state", () => {
    render(
      <AuthProvider>
        <TestComponent />
      </AuthProvider>
    );

    const loginButton = screen.getByText("Login");
    loginButton.click();

    expect(screen.getByTestId("user")).toHaveTextContent("test@example.com");
  });

  test("logout function clears user state", () => {
    render(
      <AuthProvider>
        <TestComponent />
      </AuthProvider>
    );

    // First login
    const loginButton = screen.getByText("Login");
    loginButton.click();
    expect(screen.getByTestId("user")).toHaveTextContent("test@example.com");

    // Then logout
    const logoutButton = screen.getByText("Logout");
    logoutButton.click();
    expect(screen.getByTestId("user")).toHaveTextContent("No user");
  });
});
