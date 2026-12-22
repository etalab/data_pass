class DashboardHabilitationsFacade < AbstractDashboardFacade
  def data
    @data ||= begin
      builder = search_builder
      relation = builder.build_relation(scoped_relation.where(state: displayed_states))
      authorizations_by_state = relation.to_a.group_by(&:state)

      {
        highlighted_categories: {},
        categories: {
          active: authorizations_by_state.fetch('active', []),
          revoked: authorizations_by_state.fetch('revoked', []),
        },
        search_engine: builder.search_engine
      }
    end
  end

  def model_class
    Authorization
  end

  def authorization_class
    Habilitation
  end

  def displayed_states
    %w[active revoked]
  end

  def tab_type
    'habilitations'
  end

  protected

  def search_builder_params
    super.merge(authorization_class:)
  end
end
