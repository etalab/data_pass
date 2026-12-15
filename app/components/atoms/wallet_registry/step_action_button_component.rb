class Atoms::WalletRegistry::StepActionButtonComponent < ApplicationComponent
  def initialize(url:, verb:, label:, **html_options)
    @url = url
    @verb = verb
    @label = label
    @html_options = html_options
  end

  def call
    button_tag(label, type: 'submit', name: '_method', value: verb, formaction: url, formnovalidate: true, **html_options)
  end

  private

  attr_reader :url, :verb, :label, :html_options
end
