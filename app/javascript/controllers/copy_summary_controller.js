import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { name: String, date: String, ai: Number, manual: Number }

  copy() {
    const lines = [
      `Attendance Summary — ${this.nameValue}`,
      `Date: ${this.dateValue}`,
      ``,
      `AI Count:     ${this.aiValue}`,
    ]

    if (this.manualValue > 0) {
      lines.push(`Manual Count: ${this.manualValue}`)
      const delta = Math.abs(this.aiValue - this.manualValue) / this.manualValue * 100
      lines.push(`Delta:        ±${delta.toFixed(1)}%`)
    }

    navigator.clipboard.writeText(lines.join("\n")).then(() => {
      const btn = this.element
      const original = btn.textContent
      btn.textContent = "Copied!"
      setTimeout(() => { btn.textContent = original }, 2000)
    })
  }
}
