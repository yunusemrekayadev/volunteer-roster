import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["query", "row", "empty"];

  connect() {
    this.queryTarget.closest("label").hidden = false;
    this.filter();
  }

  filter() {
    const language = document.documentElement.lang;
    const query = this.queryTarget.value.trim().toLocaleLowerCase(language);
    let matches = 0;
    for (const row of this.rowTargets) {
      const visible = row.textContent.toLocaleLowerCase(language).includes(query);
      row.hidden = !visible;
      if (visible) matches += 1;
    }
    this.emptyTarget.hidden = matches !== 0;
  }
}
