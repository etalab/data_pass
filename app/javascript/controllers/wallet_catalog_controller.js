import { Controller } from '@hotwired/stimulus'

const SEARCH_DELAY = 250

export default class extends Controller {
  static targets = ['form', 'count']

  disconnect () {
    clearTimeout(this.timer)
  }

  search () {
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.formTarget.requestSubmit(), SEARCH_DELAY)
  }

  frameLoaded (event) {
    const results = event.target.querySelector('[data-count-text]')
    if (results) this.countTarget.textContent = results.dataset.countText
  }
}
