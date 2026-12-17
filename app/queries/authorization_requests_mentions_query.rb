class AuthorizationRequestsMentionsQuery
  attr_reader :user

  def initialize(user)
    @user = user
  end

  def perform(relation)
    mentions_items = mentions_relation(relation)
    mentions_items
      .where(not_a_wallet_registry_draft(relation.arel_table))
      .where.not(applicant: user)
  end

  private

  def not_a_wallet_registry_draft(table)
    table[:type].not_eq(AuthorizationRequest::RegistreWallet.name)
      .or(table[:state].not_eq('draft'))
  end

  def mentions_relation(relation)
    table_name = relation.model.table_name
    relation.where("EXISTS (
      select 1
      from each(#{table_name}.data) as kv
      where kv.key like '%_email' and lower(kv.value) = ?
    )", user.email)
  end
end
