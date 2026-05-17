import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input"]
  static values = { url: String }

  save(event) {
    if (event.type === "keydown" && event.key !== "Enter") return

    const value = this.inputTarget.value.trim()
    if (value === "" && !this.inputTarget.dataset.previousValue) return
    if (value === this.inputTarget.dataset.previousValue) return

    this.inputTarget.dataset.previousValue = value

    fetch(this.urlValue, {
      method: "PATCH",
      headers: {
        "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]').content,
        "Content-Type": "application/json",
        "Accept": "text/vnd.turbo-stream.html"
      },
      body: JSON.stringify({ photo: { manual_count: value } })
    }).then(response => {
      if (response.ok) return response.text()
    }).then(html => {
      if (html) Turbo.renderStreamMessage(html)
    })
  }
}
