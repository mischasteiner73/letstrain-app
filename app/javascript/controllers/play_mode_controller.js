import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["mode", "percentage", "range"];

  connect() {
    this.toggle();
  }

  toggle() {
    const range = this.modeTarget.value === "range";
    this.percentageTarget.classList.toggle("hidden", range);
    this.rangeTarget.classList.toggle("hidden", !range);
  }
}
