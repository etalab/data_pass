import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static values = { scopes: Array }

  connect () {
    this.toggle = this.toggle.bind(this)
    this.element.form.addEventListener('change', this.toggle)
    this.toggle()
  }

  disconnect () {
    this.element.form.removeEventListener('change', this.toggle)
  }

  toggle () {
    const anyScopeChecked = this.scopesValue.some(scope =>
      this.element.form.querySelector(`input[type="checkbox"][value="${scope}"]:checked`)
    )

    this.element.classList.toggle('fr-hidden', !anyScopeChecked)
    this.element.disabled = !anyScopeChecked
  }
}
