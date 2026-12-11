import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static values = { url: String, statusId: String, failureMessage: String }

  connect () {
    this.form = this.element.closest('form')
    this.save = this.save.bind(this)
    this.abort = this.abort.bind(this)

    this.form.addEventListener('change', this.save)
    this.form.addEventListener('submit', this.abort)
  }

  disconnect () {
    this.form.removeEventListener('change', this.save)
    this.form.removeEventListener('submit', this.abort)
    this.abort()
  }

  save (event) {
    if (event.target.type === 'file') return

    this.abort()
    this.controller = new AbortController()
    const typing = this.typingSnapshot()

    fetch(this.urlValue, {
      method: 'POST',
      body: this.formData(),
      headers: { Accept: 'text/vnd.turbo-stream.html', 'X-CSRF-Token': this.csrfToken() },
      credentials: 'same-origin',
      signal: this.controller.signal
    })
      .then((response) => {
        if (!this.isTurboStream(response)) throw new Error('autosave failed')

        return response.text()
      })
      .then((html) => window.Turbo.renderStreamMessage(this.withoutStreamsOverTyping(html, typing)))
      .catch((error) => { if (error.name !== 'AbortError') this.showFailure() })
  }

  showFailure () {
    const status = document.getElementById(this.statusIdValue)
    if (!status) return

    status.classList.add('wx-saved--failed')
    status.textContent = this.failureMessageValue
  }

  isTurboStream (response) {
    const contentType = response.headers.get('Content-Type') || ''

    return response.ok && !response.redirected && contentType.startsWith('text/vnd.turbo-stream.html')
  }

  typingSnapshot () {
    return new Map(Array.from(this.form.elements).map((field) => [field, this.fieldState(field)]))
  }

  fieldState (field) {
    return field.type === 'checkbox' || field.type === 'radio' ? field.checked : field.value
  }

  withoutStreamsOverTyping (html, valuesWhenSent) {
    const template = document.createElement('template')
    template.innerHTML = html

    template.content.querySelectorAll('turbo-stream[target]').forEach((stream) => {
      const target = document.getElementById(stream.getAttribute('target'))
      const typedSinceSent = target && Array.from(target.querySelectorAll('input, textarea, select'))
        .some((field) => valuesWhenSent.has(field) && this.fieldState(field) !== valuesWhenSent.get(field))

      if (typedSinceSent) stream.remove()
    })

    return template.innerHTML
  }

  abort () {
    if (this.controller) this.controller.abort()
  }

  csrfToken () {
    const meta = document.querySelector('meta[name="csrf-token"]')

    return meta ? meta.content : ''
  }

  formData () {
    const data = new FormData(this.form)

    this.form.querySelectorAll('input[type="file"]').forEach((input) => data.delete(input.name))
    data.delete('authenticity_token')
    data.set('_method', 'patch')

    return data
  }
}
