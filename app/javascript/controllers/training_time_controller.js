import { Controller } from "@hotwired/stimulus";

const pad = (number) => String(number).padStart(2, "0");

// datetime-local values are local wall clock times without a zone, so they are formatted by hand
const formatLocal = (date) =>
  `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}T${pad(date.getHours())}:${pad(date.getMinutes())}`;

export default class extends Controller {
  static targets = ["startsAt", "endsAt"];

  suggestEnd() {
    if (!this.startsAtTarget.value) return;

    const end = new Date(this.startsAtTarget.value);
    if (Number.isNaN(end.getTime())) return;

    end.setHours(end.getHours() + 1);
    this.endsAtTarget.value = formatLocal(end);
  }
}
