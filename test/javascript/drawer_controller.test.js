import { Application } from "@hotwired/stimulus";
import DrawerController from "@/controllers/drawer_controller";

describe("drawer controller", () => {
  let application;

  const start = async () => {
    document.body.innerHTML = `
      <div data-controller="drawer" data-action="season-plan:changed@window->drawer#planChanged">
        <button id="toggle" data-action="drawer#toggle"></button>
        <div id="panel" data-drawer-target="panel"></div>
        <div id="changed" class="hidden" data-drawer-target="changed"></div>
      </div>`;
    application = Application.start();
    application.register("drawer", DrawerController);
    await new Promise((resolve) => setTimeout(resolve));
  };

  beforeEach(() => {
    localStorage.clear();
    window.innerWidth = 1400;
  });

  afterEach(() => application.stop());

  it("starts open on a wide screen and closes and opens with the toggle", async () => {
    await start();
    expect(document.getElementById("panel")).not.toHaveClass("hidden");

    document.getElementById("toggle").click();
    expect(document.getElementById("panel")).toHaveClass("hidden");

    document.getElementById("toggle").click();
    expect(document.getElementById("panel")).not.toHaveClass("hidden");
  });

  it("starts closed on a small screen", async () => {
    window.innerWidth = 800;
    await start();

    expect(document.getElementById("panel")).toHaveClass("hidden");
  });

  it("remembers the closed drawer", async () => {
    localStorage.setItem("lt-drawer-closed", "true");
    await start();

    expect(document.getElementById("panel")).toHaveClass("hidden");
  });

  it("shows the changed notice when the plan changes", async () => {
    await start();
    window.dispatchEvent(new CustomEvent("season-plan:changed"));

    expect(document.getElementById("changed")).not.toHaveClass("hidden");
  });
});
