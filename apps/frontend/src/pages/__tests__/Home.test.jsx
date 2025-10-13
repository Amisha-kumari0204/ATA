import { render, screen } from "@testing-library/react";
import Home from "../Home";

describe("Home Component", () => {
  test("renders welcome message", () => {
    render(<Home />);

    expect(
      screen.getByText("Welcome to the MERN Application Template")
    ).toBeInTheDocument();
  });

  test("renders as h1 element", () => {
    render(<Home />);

    const heading = screen.getByRole("heading", { level: 1 });
    expect(heading).toBeInTheDocument();
  });
});
