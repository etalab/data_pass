import { Controller } from '@hotwired/stimulus'
import { Turbo } from '@hotwired/turbo-rails'

const ARROW_KEYS = ['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight']
const CONFIRM_KEYS = [' ', 'Enter']

export default class extends Controller {
  static targets = ['result', 'reasonGroup', 'reason', 'silent', 'submit']

  connect () {
    this.reasonGroupTarget.hidden = !this.nonConformingChecked()
    this.submitTarget.classList.add('fr-hidden')
    this.element.querySelector('textarea[autofocus]')?.focus()
  }

  choose (event) {
    const selectedWithArrowKey = this.arrowKeyPressed
    this.arrowKeyPressed = false

    this.conformingUnsaved = false

    if (event.target.value === 'conforming') {
      this.reasonGroupTarget.hidden = true
      if (selectedWithArrowKey) this.conformingUnsaved = true
      else this.submit()
    } else {
      this.reasonGroupTarget.hidden = false
      if (this.reasonTarget.value.trim()) this.submit({ silent: true })
    }
  }

  navigate (event) {
    if (ARROW_KEYS.includes(event.key)) {
      this.arrowKeyPressed = true
    } else if (CONFIRM_KEYS.includes(event.key) && event.target.checked && event.target.value === 'conforming') {
      event.preventDefault()
      this.submit()
    }
  }

  saveReason () {
    if (this.nonConformingChecked()) this.submit({ silent: this.reasonTarget.value.trim() !== '' })
  }

  leave (event) {
    const trigger = event.target.closest('a[href]:not([target="_blank"]), [role="tab"]')
    if (!trigger || this.element.contains(trigger)) return

    if (!this.saving && (this.conformingUnsaved || this.reasonMissing())) this.submit()
    if (!this.saving || !trigger.href) return

    event.preventDefault()
    this.pendingUrl = trigger.href
  }

  finished (event) {
    this.saving = false
    this.silentTarget.disabled = true
    const url = this.pendingUrl
    this.pendingUrl = null
    if (url && event.detail.success) Turbo.visit(url)
  }

  submit ({ silent = false } = {}) {
    this.saving = true
    this.conformingUnsaved = false
    this.silentTarget.disabled = !silent
    this.element.requestSubmit()
  }

  reasonMissing () {
    return this.nonConformingChecked() &&
      this.reasonTarget.value.trim() === '' &&
      !this.element.querySelector('.fr-input-group--error')
  }

  nonConformingChecked () {
    return this.resultTargets.some((radio) => radio.checked && radio.value === 'non_conforming')
  }
}
