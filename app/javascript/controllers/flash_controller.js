import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.timeout = setTimeout(() => this.remove(), 4000)
  }

  dismiss() {
    clearTimeout(this.timeout)
    this.remove()
  }

  remove() {
    this.element.style.transition = "opacity 0.3s, max-height 0.3s"
    this.element.style.opacity = "0"
    this.element.style.maxHeight = "0"
    this.element.style.overflow = "hidden"
    setTimeout(() => this.element.remove(), 300)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }
}
