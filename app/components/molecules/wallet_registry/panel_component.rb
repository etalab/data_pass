class Molecules::WalletRegistry::PanelComponent < ApplicationComponent
  def initialize(title: nil, id: nil)
    @title = title
    @id = id
  end

  def call
    tag.div(class: 'wx-panel', id: @id) do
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
