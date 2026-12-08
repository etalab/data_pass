import { Controller } from '@hotwired/stimulus'

const ARROW_KEYS = ['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight']
const CONFIRM_KEYS = [' ', 'Enter']

export default class extends Controller {
  static targets = ['result', 'reasonGroup', 'reason']
  static values = { focus: Boolean }

  connect () {
    this.reasonGroupTarget.hidden = !this.nonConformingChecked()

    if (this.focusValue) this.restoreFocus()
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

  restoreFocus () {
    const invalidReason = this.reasonTarget.getAttribute('aria-describedby')
    const checkedResult = this.resultTargets.find((radio) => radio.checked)

    if (invalidReason) {
      this.reasonTarget.focus()
    } else if (checkedResult) {
      checkedResult.focus()
    }
  }
}
