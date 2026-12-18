module DashboardHelper
  def dashboard_list_title(kind, items)
    shared_title = t("dashboard.show.lists.#{kind}_title")
    definition_ids = items.filter_map { |item| item.try(:definition)&.id }.uniq
    renaming_definition_ids = definition_ids.select { |definition_id| I18n.exists?(own_list_title_key(kind, definition_id)) }

    return shared_title unless renaming_definition_ids.one?

    t(own_list_title_key(kind, renaming_definition_ids.first, among_other_forms: definition_ids.many?), default: shared_title)
  end

  private

  def own_list_title_key(kind, definition_id, among_other_forms: false)
    "dashboard.show.lists.by_definition.#{definition_id}.#{kind}_#{'mixed_' if among_other_forms}title"
  end
end
