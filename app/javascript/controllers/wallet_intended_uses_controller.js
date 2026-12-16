import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static targets = ['preview', 'previewSelect']

  connect () {
    this.showPreview(this.hasPreviewSelectTarget ? this.previewSelectTarget.value : this.previewTargets[0]?.dataset.useId)
    this.revealFocusedElement = this.revealFocusedElement.bind(this)
    document.addEventListener('turbo:load', this.revealFocusedElement, { once: true })
  }

  disconnect () {
    document.removeEventListener('turbo:load', this.revealFocusedElement)
  }

  revealFocusedElement () {
    const focused = this.element.querySelector('[autofocus]')

    if (focused && document.activeElement === focused) focused.scrollIntoView({ block: 'center' })
  }

  previewChanged () {
    this.showPreview(this.previewSelectTarget.value)
  }

  purposeChanged (event) {
    const input = event.target
    const counter = document.getElementById(input.dataset.counterId)
    const length = Array.from(input.value.trim()).length

    counter.querySelector('[data-count]').textContent = length
    counter.classList.toggle('is-over', length > Number(input.dataset.maxLength))
  }

  claimChanged (event) {
    const rulebook = event.target.closest('[data-wallet-intended-uses-target~="rulebook"]')
    const message = rulebook.querySelector('[data-claim-error]')

    if (!message || !rulebook.querySelector('input[type="checkbox"]:checked')) return

    message.remove()
    rulebook.querySelector('.fr-accordion__btn').removeAttribute('aria-describedby')
  }

  showPreview (useId) {
    this.previewTargets.forEach((preview) => { preview.hidden = preview.dataset.useId !== useId })
  }
}
