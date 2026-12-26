import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["startsOn", "endsOn"];

  // a single day is the usual case, so the end follows the start unless it already lies after it
  suggestEnd() {
    const start = this.startsOnTarget.value;
    if (!start) return;

    if (!this.endsOnTarget.value || this.endsOnTarget.value < start) {
      this.endsOnTarget.value = start;
    }
  }
}
