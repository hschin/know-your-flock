import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["endpointSection", "providerRadio"]

  connect() {
    this.toggleEndpoint()
  }

  toggleEndpoint() {
    const selected = this.providerRadioTargets.find(r => r.checked)
    const isYolo = selected?.dataset.provider === "yolov8"
    this.endpointSectionTarget.classList.toggle("hidden", !isYolo)
  }
}
