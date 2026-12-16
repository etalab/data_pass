import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static targets = ['name', 'counter', 'previewName', 'previewInitial']
  static values = { maxLength: Number, counter: String, placeholder: String }

  nameTyped () {
    const name = this.nameTarget.value
    const trimmed = name.trim()

    this.counterTarget.textContent = this.counterValue.replace('__count__', name.length)
    this.counterTarget.classList.toggle('is-over', name.length > this.maxLengthValue)
    this.previewNameTarget.textContent = trimmed || this.placeholderValue
    this.previewInitialTarget.textContent = (trimmed[0] || '?').toUpperCase()
  }
}
