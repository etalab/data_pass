class Instruction::Search::DashboardSearch
  attr_reader :search_engine, :results

  def initialize(params:, scope:)
    @params = params
    @scope = scope

    build_search
  end

  def paginated_results
    results.page(params[:page])
  end

  delegate :count, to: :results

  def self.search_terms_is_a_possible_id?(params)
    return false if params[:search_query].blank?

    main_search_input = params[:search_query][key]

    return false if main_search_input.blank?

    /^\s*[DHE]?\d{1,10}\s*$/i.match?(main_search_input)
  end

  def self.extract_id_from_search_terms(params, expected_prefix:)
    return nil unless search_terms_is_a_possible_id?(params)

    input = params[:search_query][key].to_s.strip
    return input.to_i if input.match?(/^\d+$/)

    match = input.match(/^(?:#{Array(expected_prefix).map { |prefix| Regexp.escape(prefix) }.join('|')})(\d+)$/i)
    match[1].to_i if match
  end

  def self.key
    'within_data_or_organization_name_or_organization_legal_entity_id_or_applicant_email_or_applicant_family_name_cont'
  end

  private

  attr_reader :params, :scope

  def build_search
    @search_engine = build_search_engine
    @results = build_search_results
  end

  def base_relation
    scope.includes(includes_associations)
  end

  def includes_associations
    %i[organization applicant]
  end

  def build_search_engine
    if search_terms_is_a_possible_id?
      build_id_search_engine
    else
      search = base_relation.ransack(params[:search_query])
      search.sorts = default_sort if search.sorts.empty?
      search
    end
  end

  def build_id_search_engine
    search = id_matching_relation.ransack(nil)
    search.sorts = default_sort
    search
  end

  def id_matching_relation
    extracted_id = self.class.extract_id_from_search_terms(params, expected_prefix: id_search_prefix)
    return base_relation.none unless extracted_id

    base_relation.where('CAST(id AS TEXT) LIKE ?', "#{extracted_id}%")
  end

  def id_search_prefix
    raise NotImplementedError, 'Subclasses must implement #id_search_prefix'
  end

  def build_search_results
    search_engine.result(distinct: true).except(:order).order(order_clause)
  end

  def order_clause
    column, direction = sanitized_sort
    search_engine.klass.arel_table[column].public_send(direction).nulls_last
  end

  def sanitized_sort
    sort = search_engine.sorts.first
    return parsed_default_sort unless sort && sortable_column?(sort.name)

    [sort.name, normalized_direction(sort.dir)]
  end

  def sortable_column?(name)
    search_engine.klass.column_names.include?(name)
  end

  def parsed_default_sort
    column, direction = default_sort.split
    [column, normalized_direction(direction)]
  end

  def normalized_direction(direction)
    direction == 'desc' ? :desc : :asc
  end

  def default_sort
    raise NotImplementedError, 'Subclasses must implement #default_sort'
  end

  def search_terms_is_a_possible_id?
    self.class.search_terms_is_a_possible_id?(params)
  end
end
