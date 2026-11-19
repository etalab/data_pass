import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static targets = ['alert']

  check (event) {
    if (!this.hasAlertTarget || event.detail.fetchResponse.statusCode < 500) return

    event.preventDefault()
    this.show()
  }

  show () {
    if (!this.hasAlertTarget) return

    this.alertTarget.hidden = false
    this.alertTarget.focus()
  }
}
