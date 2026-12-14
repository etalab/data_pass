import { Controller } from '@hotwired/stimulus'

const IDENTITY_FIELDS = ['given_name', 'family_name', 'email']

export default class extends Controller {
  static values = { applicant: Object }

  static targets = ['block', 'itsMe', 'notification']

  connect () {
    this.refresh()
  }

  fill (event) {
    const block = event.currentTarget.closest('[data-wallet-contacts-target="block"]')

    IDENTITY_FIELDS.forEach((field) => {
      const input = this.field(block, field)
      input.value = this.applicantValue[field] || ''
      input.dispatchEvent(new Event('input', { bubbles: true }))
      input.dispatchEvent(new Event('change', { bubbles: true }))
      input.dispatchEvent(new window.FocusEvent('focusout', { bubbles: true }))
    })

    this.announce()
    this.field(block, 'phone_number').focus()
  }

  refresh () {
    const applicantBlock = this.blockTargets.find((block) => this.isApplicant(block))

    this.itsMeTargets.forEach((button) => {
      button.hidden = Boolean(applicantBlock) && !applicantBlock.contains(button)
    })
  }

  isApplicant (block) {
    return IDENTITY_FIELDS.every((field) => {
      const value = this.comparable(this.field(block, field).value)

      return value !== '' && value === this.comparable(this.applicantValue[field])
    })
  }

  field (block, name) {
    return block.querySelector(`[data-wallet-contacts-field="${name}"]`)
  }

  comparable (value) {
    return (value || '').trim().toLowerCase()
  }

  announce () {
    this.notificationTarget.textContent = ''
    window.requestAnimationFrame(() => {
      this.notificationTarget.textContent = this.notificationTarget.dataset.message
    })
  }
}
