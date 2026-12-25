import { act } from "react";
import { screen } from "@testing-library/react";
import { mountReact } from "@/helper/mount_react";

describe("mountReact", () => {
  afterEach(() => {
    document.body.innerHTML = "";
  });

  it("renders the named component with the props from the data attribute", async () => {
    document.body.innerHTML =
      '<div data-react-component="Hello" data-props=\'{"name":"Anna"}\'></div>';
    const Hello = ({ name }) => <p>Hello {name}</p>;

    await act(async () => {
      mountReact({ Hello });
    });

    expect(screen.getByText("Hello Anna")).toBeInTheDocument();
  });

  it("ignores elements whose component is not registered", () => {
    document.body.innerHTML = '<div data-react-component="Unknown"></div>';

    expect(mountReact({})).toEqual([]);
  });
});
