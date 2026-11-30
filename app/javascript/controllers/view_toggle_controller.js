import { Controller } from "@hotwired/stimulus"

const STORAGE_KEY = "discography-view"

export default class extends Controller {
  static targets = ["grid", "gridBtn", "listBtn"]

  connect() {
    let saved = null
    try {
      saved = localStorage.getItem(STORAGE_KEY)
    } catch (e) {
      // ignore (private browsing / blocked storage)
    }

    this.apply(saved === "list" ? "list" : "grid")
  }

  setGrid() { this.switchTo("grid") }
  setList() { this.switchTo("list") }

  switchTo(view) {
    const isAlreadyActive = this.gridTarget.classList.contains("is-list") === (view === "list")
    if (isAlreadyActive) return

    if (document.startViewTransition) {
      document.startViewTransition(() => this.apply(view))
    } else {
      this.apply(view)
    }

    try {
      localStorage.setItem(STORAGE_KEY, view)
    } catch (e) {
      // ignore
    }
  }

  apply(view) {
    this.gridTarget.classList.toggle("is-list", view === "list")
    this.gridBtnTarget.classList.toggle("active", view === "grid")
    this.listBtnTarget.classList.toggle("active", view === "list")
  }
}
