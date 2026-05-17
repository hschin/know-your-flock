import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "label", "progress"]
  static values = { serviceId: Number }

  handleFiles() {
    const files = Array.from(this.inputTarget.files)
    if (files.length === 0) return

    this.progressTarget.classList.remove("hidden")
    this.progressTarget.textContent = `Uploading ${files.length} photo(s)…`

    const emptyState = document.getElementById("empty_state")
    if (emptyState) emptyState.remove()

    const uploads = files.map(file => this.uploadFile(file))

    Promise.all(uploads).then(() => {
      this.progressTarget.textContent = "Upload complete."
      setTimeout(() => this.progressTarget.classList.add("hidden"), 2000)
      this.inputTarget.value = ""
    }).catch(() => {
      this.progressTarget.textContent = "Some uploads failed."
    })
  }

  async uploadFile(file) {
    const formData = new FormData()
    formData.append("photos[]", file)

    const response = await fetch(`/services/${this.serviceIdValue}/photos`, {
      method: "POST",
      headers: {
        "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]').content,
        "Accept": "text/vnd.turbo-stream.html"
      },
      body: formData
    })

    if (response.ok) {
      const html = await response.text()
      Turbo.renderStreamMessage(html)
    }
  }
}
