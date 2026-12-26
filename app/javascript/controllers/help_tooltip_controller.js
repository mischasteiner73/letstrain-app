import { Controller } from "@hotwired/stimulus";
import tippy from "tippy.js";
import { createIcons, icons } from "lucide";

// Shows the content of the element with the given id in a tooltip when the element is clicked.
export default class extends Controller {
  static values = { templateId: String };

  connect() {
    const template = document.getElementById(this.templateIdValue);
    if (!template) return;

    this.tippy = tippy(this.element, {
      content: template.innerHTML,
      allowHTML: true,
      trigger: "click",
      theme: "light",
      placement: "top",
      maxWidth: 300,
      onMount: () => createIcons({ icons }),
    });
  }

  disconnect() {
    this.tippy?.destroy();
  }
}
