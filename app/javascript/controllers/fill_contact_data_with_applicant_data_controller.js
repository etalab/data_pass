import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static values = {
    applicantData: Object,
    fields: { type: Array, default: ['family_name', 'given_name', 'email', 'phone_number', 'job_title'] },
    exclusive: Boolean
  }

  static targets = ['notification', 'block', 'button']

  connect () {
    this.refresh()
  }

  perform (event) {
    const block = this.blockOf(event.currentTarget)

    this.fieldsValue.forEach((field) => {
      const input = this.input(block, field)
      if (!input) return

      input.value = this.applicantDataValue[field] || ''
      input.dispatchEvent(new Event('input', { bubbles: true }))
      input.dispatchEvent(new Event('change', { bubbles: true }))
      input.dispatchEvent(new window.FocusEvent('focusout', { bubbles: true }))
    })

    if (!this.exclusiveValue) this.hide(event.currentTarget, true)

    this.announce()
    this.nextFieldToFill(block)?.focus()
  }

  refresh () {
    if (!this.exclusiveValue) return

    const applicantBlock = this.blockTargets.find((block) => this.isApplicant(block))

    this.buttonTargets.forEach((button) => {
      this.hide(button, Boolean(applicantBlock) && !applicantBlock.contains(button))
    })
  }

  hide (button, hidden) {
    button.classList.toggle('fr-hidden', hidden)
  }

  blockOf (button) {
    return this.blockTargets.find((block) => block.contains(button)) || this.element
  }

  input (block, field) {
    return block.querySelector(`input[id$="_${field}"], textarea[id$="_${field}"]`)
  }

  nextFieldToFill (block) {
    const inputs = [...block.querySelectorAll('input:not([type="hidden"]), textarea')]

    return inputs.find((input) => input.value === '') || inputs[0]
  }

  isApplicant (block) {
    return this.fieldsValue.every((field) => {
      const value = this.comparable(this.input(block, field)?.value)

      return value !== '' && value === this.comparable(this.applicantDataValue[field])
    })
  }

  comparable (value) {
    return (value || '').trim().toLowerCase()
  }

  announce () {
    if (!this.hasNotificationTarget) return

    this.notificationTarget.textContent = ''
    window.requestAnimationFrame(() => {
      this.notificationTarget.textContent = this.notificationTarget.dataset.message
    })
  }
}
