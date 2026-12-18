import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static targets = ['form']

  connect () {
    if (this.reachedThroughHistory()) return

    this.formTarget.requestSubmit()
  }

  reachedThroughHistory () {
    const navigation = window.performance.getEntriesByType('navigation')[0]

    return navigation?.type === 'back_forward' || document.documentElement.hasAttribute('data-turbo-preview')
  }
}
