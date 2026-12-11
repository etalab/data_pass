import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  connect () {
    this.enable = () => this.toggleSubmitButtons(false)
    window.addEventListener('pageshow', this.enable)
  }

  disconnect () {
    window.removeEventListener('pageshow', this.enable)
  }

  disable () {
    this.toggleSubmitButtons(true)
  }

  toggleSubmitButtons (disabled) {
    this.element.querySelectorAll('[type="submit"]').forEach((button) => { button.disabled = disabled })
  }
}
