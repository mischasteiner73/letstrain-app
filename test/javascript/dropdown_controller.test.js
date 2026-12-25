import { Application } from "@hotwired/stimulus";
import DropdownController from "@/controllers/dropdown_controller";

describe("dropdown controller", () => {
  let application;

  beforeEach(async () => {
    document.body.innerHTML = `
      <div id="outside"></div>
      <div data-controller="dropdown">
        <button id="toggle" data-action="click->dropdown#toggle"></button>
        <div id="menu" class="hidden" data-dropdown-target="menu"></div>
      </div>`;
    application = Application.start();
    application.register("dropdown", DropdownController);
    await new Promise((resolve) => setTimeout(resolve));
  });

  afterEach(() => application.stop());

  const menu = () => document.getElementById("menu");

  it("toggles the menu when the button is clicked", () => {
    document.getElementById("toggle").click();
    expect(menu()).not.toHaveClass("hidden");

    document.getElementById("toggle").click();
    expect(menu()).toHaveClass("hidden");
  });

  it("closes on a click outside, but not on a click inside", () => {
    document.getElementById("toggle").click();

    menu().click();
    expect(menu()).not.toHaveClass("hidden");

    document.getElementById("outside").click();
    expect(menu()).toHaveClass("hidden");
  });

  it("closes on escape", () => {
    document.getElementById("toggle").click();

    document.dispatchEvent(new KeyboardEvent("keydown", { key: "Escape" }));

    expect(menu()).toHaveClass("hidden");
  });
});
