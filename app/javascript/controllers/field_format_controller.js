import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static values = { rules: Object }
  static targets = ['announcer']

  connect () {
    this.check = this.check.bind(this)
    this.element.addEventListener('focusout', this.check)
  }

  disconnect () {
    this.element.removeEventListener('focusout', this.check)
  }

  check (event) {
    const input = event.target
    const kind = input.dataset && input.dataset.fieldFormatKind
    if (!kind) return

    const rule = this.rulesValue[kind]
    const value = this.normalize(kind, input.value)
    const valid = value === '' || this.respects(kind, input, value, rule)

    this.display(input, valid ? null : this.message(kind, input, value, rule))
  }

  respects (kind, input, value, rule) {
    if (kind === 'max_length') return input.value.length <= Number(input.dataset.fieldFormatMaxLength)
    if (kind === 'purpose') return !this.tooLong(input, value) && new RegExp(rule.pattern, rule.flags).test(value)
    if (kind === 'date_not_past') return value >= this.today()
    if (kind === 'date_after') return this.afterStart(input, value)

    return new RegExp(rule.pattern, rule.flags).test(value)
  }

  message (kind, input, value, rule) {
    if (input.dataset.fieldFormatMessage) return input.dataset.fieldFormatMessage
    if (kind === 'purpose') return (this.tooLong(input, value) ? rule.too_long_message : rule.message).replace('__count__', value.length)

    return rule.message.replace('__count__', input.value.length)
  }

  tooLong (input, value) {
    return value.length > Number(input.dataset.maxLength)
  }

  afterStart (input, value) {
    const start = document.getElementById(input.dataset.fieldFormatAfter)

    return !start || start.value === '' || value > start.value
  }

  today () {
    const now = new Date()
    const pad = (number) => String(number).padStart(2, '0')

    return `${now.getFullYear()}-${pad(now.getMonth() + 1)}-${pad(now.getDate())}`
  }

  normalize (kind, value) {
    const trimmed = value.trim()
    if (kind !== 'french_phone') return trimmed

    return trimmed.replace(/(\+\d{1,3})\s*\(\s*0\s*\)/, '$1 ').replace(/[()]/g, '').replace(/\s+/g, ' ').trim()
  }

  display (input, message) {
    const group = input.closest('.fr-input-group')
    const messageId = `${input.id}-format-message`
    const existing = document.getElementById(messageId)

    if (existing) existing.remove()
    if (input.value !== input.defaultValue) this.removeServerMessage(input)

    const inError = Boolean(message) || Boolean(document.getElementById(this.serverMessageId(input)))
    group.classList.toggle('fr-input-group--error', inError)
    input.classList.toggle('fr-input--error', inError)
    this.describe(input, messageId, Boolean(message))

    if (!message) return

    const paragraph = document.createElement('p')
    paragraph.id = messageId
    paragraph.className = 'fr-message fr-message--error'
    paragraph.textContent = message
    input.insertAdjacentElement('afterend', paragraph)
    this.announce(`${this.announcedLabel(input)} : ${message}`)
  }

  announce (text) {
    if (!this.hasAnnouncerTarget) return

    this.announcerTarget.textContent = ''
    window.setTimeout(() => { this.announcerTarget.textContent = text }, 100)
  }

  announcedLabel (input) {
    const prefixed = input.closest('[data-field-format-announcement-prefix]')
    const label = this.labelText(input)

    return prefixed ? `${prefixed.dataset.fieldFormatAnnouncementPrefix}, ${label}` : label
  }

  labelText (input) {
    const label = input.labels && input.labels[0]
    if (!label) return ''

    const copy = label.cloneNode(true)
    copy.querySelectorAll('.fr-hint-text').forEach((hint) => hint.remove())

    return copy.textContent.replace('*', '').replace(/\s+/g, ' ').trim()
  }

  removeServerMessage (input) {
    const serverMessage = document.getElementById(this.serverMessageId(input))
    if (!serverMessage) return

    serverMessage.remove()
    this.describe(input, serverMessage.id, false)
  }

  serverMessageId (input) {
    return `${input.id}-messages`
  }

  describe (input, messageId, add) {
    const ids = (input.getAttribute('aria-describedby') || '').split(' ').filter((id) => id && id !== messageId)
    if (add) ids.push(messageId)

    if (ids.length) {
      input.setAttribute('aria-describedby', ids.join(' '))
    } else {
      input.removeAttribute('aria-describedby')
    }
  }
}
