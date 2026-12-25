import { Controller } from "@hotwired/stimulus";
import TomSelect from "tom-select";

export default class extends Controller {
  connect() {
    if (document.querySelector('meta[name="testing"]')) {
      return;
    }

    this.select = new TomSelect(this.element, { create: false });
  }

  disconnect() {
    this.select?.destroy();
  }
}
