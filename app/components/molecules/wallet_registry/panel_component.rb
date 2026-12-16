class Molecules::WalletRegistry::PanelComponent < ApplicationComponent
  CLASSES = 'wx-panel fr-background-default--grey fr-px-2w fr-py-5v fr-p-md-4w fr-mb-3w'.freeze

  def initialize(title: nil, id: nil)
    @title = title
    @id = id
  end

  def call
    tag.div(class: CLASSES, id: @id) do
      safe_join([title_tag, content].compact)
    end
  end

  private

  def title_tag
    return if @title.blank?

    tag.div(class: 'wx-panel-title fr-mb-1w') do
      tag.h3(@title, class: 'fr-h5 fr-mb-0')
    end
  end
end
