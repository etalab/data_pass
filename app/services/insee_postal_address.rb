class INSEEPostalAddress
  STREET_TYPES = {
    'ALL' => 'allée', 'AV' => 'avenue', 'BD' => 'boulevard', 'CAR' => 'carrefour', 'CHE' => 'chemin',
    'CHS' => 'chaussée', 'CITE' => 'cité', 'COR' => 'corniche', 'CRS' => 'cours', 'DOM' => 'domaine',
    'DSC' => 'descente', 'ECA' => 'écart', 'ESP' => 'esplanade', 'FG' => 'faubourg', 'GR' => 'grande rue',
    'HAM' => 'hameau', 'HLE' => 'halle', 'IMP' => 'impasse', 'LD' => 'lieu-dit', 'LOT' => 'lotissement',
    'MAR' => 'marché', 'MTE' => 'montée', 'PASS' => 'passage', 'PL' => 'place', 'PLN' => 'plaine',
    'PLT' => 'plateau', 'PRO' => 'promenade', 'PRV' => 'parvis', 'QUA' => 'quartier', 'QUAI' => 'quai',
    'RES' => 'résidence', 'RLE' => 'ruelle', 'ROC' => 'rocade', 'RPT' => 'rond-point', 'RTE' => 'route',
    'RUE' => 'rue', 'SEN' => 'sentier', 'SQ' => 'square', 'TPL' => 'terre-plein', 'TRA' => 'traverse',
    'VLA' => 'villa', 'VLGE' => 'village'
  }.freeze
  LOWERCASE_WORDS = %w[à au aux d de des du en et l la le les sous sur].freeze
  REPETITION_INDICES = { 'B' => 'bis', 'T' => 'ter', 'Q' => 'quater', 'C' => 'quinquies' }.freeze
  WITHHELD_VALUE = '[ND]'.freeze

  def initialize(address_payload)
    @address_payload = address_payload || {}
  end

  def to_s
    [formatted_street, formatted_town].compact_blank.join(', ')
  end

  def known?
    address_payload.values.exclude?(WITHHELD_VALUE) && town_known?
  end

  private

  attr_reader :address_payload

  def formatted_street
    [street_number, street_type, formatted_street_name].compact_blank.join(' ')
  end

  def street_number
    repetition_index = address_payload['indiceRepetitionEtablissement'].to_s

    [address_payload['numeroVoieEtablissement'], REPETITION_INDICES.fetch(repetition_index.upcase, repetition_index.downcase)].compact_blank.join(' ')
  end

  def street_type
    code = address_payload['typeVoieEtablissement'].to_s

    STREET_TYPES.fetch(code.upcase, code.downcase)
  end

  def formatted_street_name
    capitalize_name(address_payload['libelleVoieEtablissement'], capitalize_first_word: street_type.blank?)
  end

  def formatted_town
    [address_payload['codePostalEtablissement'], capitalize_name(address_payload['libelleCommuneEtablissement'], capitalize_first_word: true)].compact_blank.join(' ')
  end

  def town_known?
    address_payload['codePostalEtablissement'].present? && address_payload['libelleCommuneEtablissement'].present?
  end

  def capitalize_name(text, capitalize_first_word:)
    words = text.to_s.downcase.split(/([\s-])/)

    words.each_with_index.map { |word, index| index.zero? && capitalize_first_word ? word.capitalize : capitalize_unless_lowercase_word(word) }.join
  end

  def capitalize_unless_lowercase_word(word)
    LOWERCASE_WORDS.include?(word) ? word : word.capitalize
  end
end
