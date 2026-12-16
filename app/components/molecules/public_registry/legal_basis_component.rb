class Molecules::PublicRegistry::LegalBasisComponent < ApplicationComponent
  COLLAPSE_ID = 'public-registry-legal-basis-rest'.freeze
  URL = %r{https?://[^\s<>"]*[^\s<>".,;:!?)\]»’']}
  NO_BREAK_SPACE = ' '.freeze
  ELLIPSIS = '…'.freeze

  def initialize(text:)
    @legal_basis = Molecules::PublicRegistry::LegalBasisText.new(text)
  end

  attr_reader :legal_basis

  delegate :folded?, to: :legal_basis

  def paragraphs(value, ellipsis: false)
    blocks = value.split("\n\n")
    safe_join(
      blocks.each_with_index.map do |block, index|
        last = index == blocks.size - 1
        tag.p(paragraph_content(block, ellipsis && last), class: last ? 'fr-mb-0' : 'fr-mb-2w')
      end
    )
  end

  private

  def paragraph_content(block, with_ellipsis)
    lines = safe_join(block.split("\n").map { |line| linkified(line) }, tag.br)
    with_ellipsis ? safe_join([lines, ellipsis_mark]) : lines
  end

  def linkified(line)
    safe_join(line.split(/(#{URL})/o).map { |part| part.match?(/\A#{URL}\z/o) ? external_link(part) : part })
  end

  def external_link(url)
    link_to(url, url, target: '_blank', rel: 'noopener noreferrer', title: t('.new_window_title', url:))
  end

  def ellipsis_mark
    text = legal_basis.head_ends_with_punctuation? ? "#{NO_BREAK_SPACE}#{ELLIPSIS}" : ELLIPSIS
    tag.span(text, class: 'r-legal-basis__ellipsis', 'aria-hidden': 'true')
  end
end
