import { Controller } from "@hotwired/stimulus";

const STORAGE_KEY = "lt-drawer-closed";
const SMALL_SCREEN = 1024;

// Opens and closes the drawer on the right. The choice is kept for the next page, a small screen starts closed.
export default class extends Controller {
  static targets = ["panel", "changed"];

  connect() {
    const stored = localStorage.getItem(STORAGE_KEY);
    const closed =
      stored === null ? window.innerWidth <= SMALL_SCREEN : stored === "true";
    this.panelTargets.forEach((panel) =>
      panel.classList.toggle("hidden", closed),
    );
  }

  toggle() {
    const closed = !this.panelTargets[0].classList.contains("hidden");
    this.panelTargets.forEach((panel) =>
      panel.classList.toggle("hidden", closed),
    );
    localStorage.setItem(STORAGE_KEY, closed);
  }

  // The plan was changed by hand, so the violations shown are outdated.
  planChanged() {
    this.changedTargets.forEach((notice) => notice.classList.remove("hidden"));
  }
}
