import { Controller } from '@hotwired/stimulus'

const ARROW_KEYS = ['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight']
const CONFIRM_KEYS = [' ', 'Enter']

export default class extends Controller {
  static targets = ['result', 'reasonGroup']

  connect () {
    this.reasonGroupTarget.hidden = !this.nonConformingChecked()
  }

  choose (event) {
    const selectedWithArrowKey = this.arrowKeyPressed
    this.arrowKeyPressed = false

    if (event.target.value === 'conforming') {
      this.reasonGroupTarget.hidden = true
      if (!selectedWithArrowKey) this.element.requestSubmit()
    } else {
      this.reasonGroupTarget.hidden = false
    }
  }

  navigate (event) {
    if (ARROW_KEYS.includes(event.key)) {
      this.arrowKeyPressed = true
    } else if (CONFIRM_KEYS.includes(event.key) && event.target.checked && event.target.value === 'conforming') {
      event.preventDefault()
      this.element.requestSubmit()
    }
  }

  nonConformingChecked () {
    return this.resultTargets.some((radio) => radio.checked && radio.value === 'non_conforming')
  }
}
