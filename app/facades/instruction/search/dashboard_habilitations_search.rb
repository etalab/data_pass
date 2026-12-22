class Instruction::Search::DashboardHabilitationsSearch < Instruction::Search::DashboardSearch
  private

  def base_relation
    super.where.not(type: WalletRegistration.name)
  end

  def includes_associations
    super + %i[request]
  end

  def id_search_prefix
    Habilitation::ID_PREFIX
  end

  def default_sort
    'created_at desc'
  end
end
