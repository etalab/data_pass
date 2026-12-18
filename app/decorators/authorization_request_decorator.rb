class AuthorizationRequestDecorator < ApplicationDecorator # rubocop:disable Metrics/ClassLength
  include ContactWording

  TransferredSubject = Data.define(:kind, :formatted_id)

  delegate_all

  decorates_association :organization

  def intitule
    object.data['intitule']
  end

  def to_partial_path
    'authorization_requests/card'
  end

  def date
    if reopening_validated?
      t('authorization_requests.card.created_and_updated_at', created_date: l(created_at, format: '%d/%m/%Y'), updated_date: l(latest_authorization.created_at, format: '%d/%m/%Y'))
    elsif reopening?
      # FRIDAY'S SHAMELESS BUGFIX
      reopened_date = if reopened_at
                        l(reopened_at, format: '%d/%m/%Y')
                      else
                        '-'
                      end
      t('authorization_requests.card.reopened_at', reopened_date:)
    else
      t('authorization_requests.card.created_at', created_date: l(created_at, format: '%d/%m/%Y'))
    end
  end

  def only_in_contacts?(user)
    user != object.applicant &&
      object.contact_types_for(user).present?
  end

  def blocks
    @blocks ||= begin
      static_block_names = object.form.static_blocks.pluck(:name)

      object.definition.blocks.map do |block|
        block.merge(editable: static_block_names.exclude?(block[:name]))
      end
    end
  end

  def editable_blocks
    blocks.select { |block| block[:editable] }
  end

  def static_blocks
    blocks - editable_blocks
  end

  def unverified_organization_affiliation?
    applicant.organizations_users.where(organization:, verified: false).any?
  end

  def contact_full_name(contact_type)
    [
      object.data["#{contact_type}_given_name"],
      object.data["#{contact_type}_family_name"],
    ].compact.join(' ')
  end

  def skip_contact_attribute?(contact_type, contact_attribute)
    contact_definition = model.contact_definitions.find { |definition| definition.type == contact_type }
    return true if contact_definition&.excluded_attributes&.include?(contact_attribute)

    model.public_send(:"#{contact_type}_type") == 'organization' &&
      %w[family_name given_name job_title].include?(contact_attribute)
  end

  def contact_info(contact_type)
    t("authorization_request_forms.#{object.form.id.underscore}.#{contact_type}.info", default: nil) ||
      t("authorization_request_forms.#{object.model_name.element}.#{contact_type}.info", default: nil) ||
      t("authorization_request_forms.default.#{contact_type}.info", default: nil)
  end

  def display_prefilled_banner_for_each_block?
    object.form.multiple_steps?
  end

  def display_card_stage_footer? # rubocop:disable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/PerceivedComplexity
    return false unless definition.multi_stage?

    if definition.stage.type == 'sandbox'
      return false if (draft? || submitted?) && !any_next_stage_authorization_exists?
      return false if reopening? && !any_next_stage_authorization_exists?
      return false if reopening? && any_next_stage_authorization_exists? && (draft? || submitted?)
    else
      return false if reopening?
      return false if last_stage_request_without_previous_stages_authorizations? && (draft? || submitted?)
      return true if draft? || submitted?
      return false unless definition.next_stage?
    end

    validated? || submitted?
  end

  def last_stage_request_without_previous_stages_authorizations?
    authorization_request.authorizations.where.not(authorization_request_class: type).none?
  end

  def display_card_reopening_footer?
    if definition.multi_stage?
      !display_card_stage_footer? &&
        reopening?
    else
      reopening?
    end
  end

  def transferred_subject
    if latest_authorization.present?
      TransferredSubject.new(kind: :habilitation, formatted_id: latest_authorization.formatted_id)
    else
      TransferredSubject.new(kind: :demande, formatted_id:)
    end
  end

  def next_stage_already_started?
    return false unless definition.multi_stage?

    return false if definition.stage.type == 'sandbox'

    draft? || submitted?
  end

  def prefilled_data?(keys)
    return false if empty_form_data?

    form_data_keys = (object.form.initialize_with.keys - %i[scopes])
    keys = keys.map(&:to_sym)

    form_data_keys.intersect?(keys) ||
      prefilled_scopes?(keys)
  end

  def card_name
    object.name.truncate(50)
  end

  def card_description
    return t('authorization_requests.card.wallet_registry_description') if object.definition.wallet_registry?

    t('authorization_requests.card.description', definition_name: object.definition.name, form_name: object.form.name)
  end

  def applicant_details
    highlighted = object.applicant == h.current_user

    h.content_tag(:p, class: ['fr-card__detail', 'fr-icon-user-fill', { 'fr-text-title--blue-france': highlighted }]) do
      card_provider_applicant_details(h.current_user)
    end
  end

  def reopening_validated?
    if object.multi_stage?
      object.authorizations.many? { |a| a.authorization_request_class == object.type }
    else
      object.reopened_at.present? &&
        object.reopened_at < object.last_validated_at
    end
  rescue NoMethodError
    false
  end

  def dirty_related_errors
    return [] unless object.dirty_from_v1?
    return [] if object.valid?(:submit)

    object.errors.reject { |e| e.type == :all_terms_not_accepted }
  end

  def status_badge(no_icon: false, scope: nil, extra_css_class: nil)
    h.content_tag(
      :span,
      t(status_badge_translation(scope)),
      class: [
        'fr-badge',
        no_icon ? 'fr-badge--no-icon' : nil,
        extra_css_class,
      ]
        .concat(status_badge_class)
        .compact,
    )
  end

  def reopening_badge(extra_css_class: nil)
    return unless reopening?

    h.content_tag(
      :span,
      t('authorization_request.reopening'),
      class: "fr-badge fr-badge--purple-glycine #{extra_css_class}",
    )
  end

  def stage_badge(css_class: nil)
    return unless definition.stage.exists?

    h.content_tag(
      :span,
      t("authorization_request.stage.#{definition.stage.type}"),
      class: ['fr-badge', 'fr-badge--no-icon', stage_badge_class, css_class],
    )
  end

  def unread_message_badge
    count = context.fetch(:unread_from_applicant_count_by_id, {})[id].to_i
    return if count <= 0

    h.content_tag(
      :span,
      t('instruction.dashboard.authorization_requests.new_message_badge', count:),
      class: 'fr-badge unread-message-dot',
    )
  end

  def available_france_connect_authorizations
    return [] if organization.blank?

    organization
      .valid_authorizations_of(AuthorizationRequest::FranceConnect)
      .reject(&:auto_generated?)
      .map(&:decorate)
  end

  private

  def stage_badge_class
    case definition.stage.type
    when 'sandbox'
      'fr-badge--brown-caramel'
    when 'production'
      'fr-badge--orange-terre-battue'
    end
  end

  def status_badge_class
    case state
    when 'draft'
      %w[fr-badge--grey fr-badge--no-icon]
    when 'changes_requested'
      %w[fr-badge--warning]
    when 'submitted'
      %w[fr-badge--info]
    when 'validated'
      %w[fr-badge--success]
    when 'refused', 'revoked'
      %w[fr-badge--error]
    when 'archived'
      %w[fr-badge--secondary]
    end
  end

  def status_badge_translation(scope)
    shared_key = case scope
                 when :instruction, 'instruction'
                   "instruction.authorization_requests.index.status.#{state}"
                 else
                   "authorization_request.status.#{state}"
                 end

    definition_status_key = "authorization_request.status_by_definition.#{definition.id}.#{state}"
    I18n.exists?(definition_status_key) ? definition_status_key : shared_key
  end

  def card_provider_applicant_details(user)
    if only_in_contacts?(user)
      current_user_is_a_contact(user)
    elsif object.applicant == user
      current_user_is_applicant
    else
      default_applicant_full_name
    end
  end

  def request_model_element
    object.model_name.element
  end

  def current_user_is_a_contact(user)
    t('authorization_requests.card.current_user_mentions', contact_types: humanized_contact_types_for(user).to_sentence)
  end

  def current_user_is_applicant
    t('authorization_requests.card.current_user_is_applicant')
  end

  def default_applicant_full_name
    t('authorization_requests.card.applicant_request', applicant_full_name: object.applicant.full_name)
  end

  def prefilled_scopes?(keys)
    return false unless object.form.initialize_with.key?(:scopes) && object.form.initialize_with[:scopes].present?

    keys.include?(:scopes) &&
      object.form.initialize_with[:scopes].any?
  end

  def empty_form_data?
    object.form.initialize_with.blank? ||
      object.form.initialize_with == { scopes: [] }
  end
end
