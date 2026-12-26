import { Controller } from "@hotwired/stimulus";

// Counts the seconds down to the given time and stops at zero.
export default class extends Controller {
  static values = { endsAt: String };

  connect() {
    this.update();
    this.timer = setInterval(() => this.update(), 1000);
  }

  disconnect() {
    clearInterval(this.timer);
  }

  update() {
    const seconds = Math.max(
      0,
      Math.ceil((new Date(this.endsAtValue) - Date.now()) / 1000),
    );
    this.element.textContent = `${seconds} s`;
    if (seconds === 0) clearInterval(this.timer);
  }
}
