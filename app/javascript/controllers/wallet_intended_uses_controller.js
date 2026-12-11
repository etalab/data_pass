import { Controller } from '@hotwired/stimulus'

const COLLAPSED_ICON = 'fr-icon-arrow-down-s-line'
const EXPANDED_ICON = 'fr-icon-arrow-up-s-line'

export function plural (wordings, count) {
  const form = count === 0 ? 'zero' : (count === 1 ? 'one' : 'other')

  return wordings[form].replace('__count__', count)
}

export default class extends Controller {
  static targets = ['card', 'cardToggle', 'title', 'totals', 'purposeCounter', 'attestation', 'claimsCount', 'group', 'groupCount', 'groupToggle', 'sectionToggle', 'preview', 'previewSelect', 'claimError']
  static values = { wordings: Object }

  connect () {
    this.cardTargets.forEach((card) => this.setCardOpen(card, card.dataset.open === 'true'))
    this.attestationTargets.forEach((attestation) => this.initializeGroups(attestation))
    this.sectionToggleTargets.forEach((button) => this.setExpanded(button, false))
    this.showPreview(this.hasPreviewSelectTarget ? this.previewSelectTarget.value : this.previewTargets[0]?.dataset.useId)
  }

  toggleCard (event) {
    const card = event.currentTarget.closest('[data-wallet-intended-uses-target~="card"]')

    this.setCardOpen(card, event.currentTarget.getAttribute('aria-expanded') !== 'true')
  }

  toggleGroup (event) {
    const button = event.currentTarget
    const expanded = button.getAttribute('aria-expanded') !== 'true'

    this.setExpanded(button, expanded)
    button.firstChild.textContent = expanded ? this.wordingsValue.hideClaims : this.wordingsValue.showClaims
  }

  toggleSection (event) {
    this.setExpanded(event.currentTarget, event.currentTarget.getAttribute('aria-expanded') !== 'true')
  }

  nameChanged (event) {
    const card = this.cardOf(event.target)
    const name = event.target.value.trim()
    const title = card.querySelector('[data-wallet-intended-uses-target~="title"]')

    if (name) title.textContent = name
    this.previewOptionsOf(card).forEach((option) => { if (name) option.textContent = name })
  }

  purposeChanged (event) {
    const input = event.target
    const length = input.value.trim().length
    const counter = this.cardOf(input).querySelector('[data-wallet-intended-uses-target~="purposeCounter"]')

    counter.textContent = this.wordingsValue.purposeCounter.replace('__count__', length)
    counter.classList.toggle('is-over', length > Number(input.dataset.maxLength))
  }

  claimChanged (event) {
    const card = this.cardOf(event.target)
    const attestation = event.target.closest('[data-wallet-intended-uses-target~="attestation"]')
    const group = event.target.closest('[data-wallet-intended-uses-target~="group"]')

    attestation.querySelector('[data-wallet-intended-uses-target~="claimsCount"]').textContent = plural(this.wordingsValue.claimsCount, this.checkedIn(attestation).length)
    group.querySelector('[data-wallet-intended-uses-target~="groupCount"]').textContent = plural(this.wordingsValue.groupCount, this.checkedIn(group).length)
    this.refreshTotals(card)
    if (this.checkedIn(attestation).length > 0) this.clearClaimError(attestation)
  }

  disconnect () {
    window.cancelAnimationFrame(this.scrollFrame)
  }

  previewChanged () {
    this.showPreview(this.previewSelectTarget.value)
  }

  followFocus (event) {
    this.follow(this.cardOf(event.target))
  }

  followScroll () {
    if (!this.hasPreviewSelectTarget || this.scrollFrame) return

    this.scrollFrame = window.requestAnimationFrame(() => {
      this.scrollFrame = null
      this.follow(this.cardAtReadingLine())
    })
  }

  follow (card) {
    if (!this.hasPreviewSelectTarget || !card || card.dataset.useId === this.previewSelectTarget.value) return

    this.previewSelectTarget.value = card.dataset.useId
    this.showPreview(card.dataset.useId)
  }

  cardAtReadingLine () {
    const readingLine = window.innerHeight / 3
    const reached = this.cardTargets.filter((card) => card.getBoundingClientRect().top <= readingLine)

    return reached[reached.length - 1] || this.cardTargets[0]
  }

  setCardOpen (card, open) {
    const button = card.querySelector('[data-wallet-intended-uses-target~="cardToggle"]')

    this.setExpanded(button, open)
    button.firstChild.textContent = open ? this.wordingsValue.collapse : this.wordingsValue.edit
  }

  initializeGroups (attestation) {
    attestation.querySelectorAll('[data-wallet-intended-uses-target~="groupToggle"]').forEach((button) => {
      this.setExpanded(button, false)
      button.firstChild.textContent = this.wordingsValue.showClaims
    })
  }

  setExpanded (button, expanded) {
    const controlled = document.getElementById(button.getAttribute('aria-controls'))

    button.setAttribute('aria-expanded', String(expanded))
    button.classList.toggle(EXPANDED_ICON, expanded)
    button.classList.toggle(COLLAPSED_ICON, !expanded)
    if (controlled) controlled.hidden = !expanded
  }

  clearClaimError (attestation) {
    const button = attestation.querySelector('.fr-accordion__btn')
    const message = attestation.querySelector('[data-wallet-intended-uses-target~="claimError"]')
    if (!message) return

    message.remove()
    button.removeAttribute('aria-describedby')
  }

  refreshTotals (card) {
    const attestations = card.querySelectorAll('[data-wallet-intended-uses-target~="attestation"]')
    const text = attestations.length === 0
      ? this.wordingsValue.noAttestation
      : `${plural(this.wordingsValue.attestationsTotal, attestations.length)}, ${plural(this.wordingsValue.claimsTotal, this.checkedIn(card).length)}`

    card.querySelectorAll('[data-wallet-intended-uses-target~="totals"]').forEach((element) => { element.textContent = text })
  }

  showPreview (useId) {
    this.previewTargets.forEach((preview) => { preview.hidden = preview.dataset.useId !== useId })
  }

  checkedIn (element) {
    return Array.from(element.querySelectorAll('input[type="checkbox"]:checked'))
  }

  cardOf (element) {
    return element.closest('[data-wallet-intended-uses-target~="card"]')
  }

  previewOptionsOf (card) {
    return this.hasPreviewSelectTarget ? Array.from(this.previewSelectTarget.options).filter((option) => option.value === card.dataset.useId) : []
  }
}
