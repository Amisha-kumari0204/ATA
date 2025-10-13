import { render, screen } from "@testing-library/react";
import { BrowserRouter } from "react-router-dom";
import Navbar from "../Navbar";

const renderWithRouter = (component) => {
  return render(<BrowserRouter>{component}</BrowserRouter>);
};

describe("Navbar Component", () => {
  test("renders navigation links", () => {
    renderWithRouter(<Navbar />);

    expect(screen.getByText("Home")).toBeInTheDocument();
    expect(screen.getByText("Login")).toBeInTheDocument();
  });

  test("has correct links", () => {
    renderWithRouter(<Navbar />);

    const homeLink = screen.getByRole("link", { name: "Home" });
    const loginLink = screen.getByRole("link", { name: "Login" });

    expect(homeLink).toHaveAttribute("href", "/");
    expect(loginLink).toHaveAttribute("href", "/login");
  });
});
