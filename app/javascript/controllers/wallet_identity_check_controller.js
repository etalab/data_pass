import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static targets = ['result', 'reasonGroup', 'reason']
  static values = { focus: Boolean }

  connect () {
    this.reasonGroupTarget.hidden = !this.nonConformingChecked()

    if (this.focusValue) this.restoreFocus()
  }

  choose (event) {
    if (event.target.value === 'conforming') {
      this.reasonGroupTarget.hidden = true
      this.element.requestSubmit()
    } else {
      this.reasonGroupTarget.hidden = false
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
