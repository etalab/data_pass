RSpec.describe Setting::ValueParser do
  def parse(type, input)
    described_class.new(type).parse(input)
  end

  def refusal_of(type, input)
    parse(type, input)
    nil
  rescue described_class::InvalidValue => e
    e.reason
  end

  it 'refuses an empty value whatever the type' do
    %i[string integer duration list enabled_if_true enabled_unless_false].each do |type|
      expect(refusal_of(type, "  \n")).to eq(:blank)
    end
  end

  it 'strips what surrounds a string' do
    expect(parse(:string, "  a value \n")).to eq('a value')
  end

  it 'accepts a whole number for an integer and a duration' do
    expect(parse(:integer, ' 250 ')).to eq('250')
    expect(parse(:duration, '3600')).to eq('3600')
  end

  it 'drops the leading zeros, which would be read as an octal number' do
    expect(parse(:integer, '0900')).to eq('900')
    expect(parse(:duration, '08')).to eq('8')
  end

  it 'refuses anything else than a whole number above zero' do
    ['abc', '-1', '1.5', '12 000', '1e3', '0', '000'].each do |input|
      expect(refusal_of(:integer, input)).to eq(:not_a_whole_number)
      expect(refusal_of(:duration, input)).to eq(:not_a_whole_number)
    end
  end

  it 'accepts only addresses when the setting holds emails' do
    expect(described_class.new(:string, format: :email).parse('bureau@exemple.gouv.fr')).to eq('bureau@exemple.gouv.fr')
    expect(described_class.new(:list, format: :email).parse("a@exemple.fr\nb@exemple.fr")).to eq('a@exemple.fr,b@exemple.fr')
  end

  it 'refuses a value that is not an address when the setting holds emails' do
    expect { described_class.new(:string, format: :email).parse('bureau.exemple.gouv.fr') }
      .to raise_error(described_class::InvalidValue) { |error| expect(error.reason).to eq(:not_an_email) }
    expect { described_class.new(:list, format: :email).parse("a@exemple.fr\npas une adresse") }
      .to raise_error(described_class::InvalidValue) { |error| expect(error.reason).to eq(:not_an_email) }
  end

  it 'accepts only true and false for a switch' do
    expect(parse(:enabled_if_true, 'true')).to eq('true')
    expect(parse(:enabled_unless_false, 'false')).to eq('false')
    expect(refusal_of(:enabled_unless_false, 'False')).to eq(:not_a_switch_position)
    expect(refusal_of(:enabled_if_true, '1')).to eq(:not_a_switch_position)
  end

  it 'normalizes a list given one item per line' do
    expect(parse(:list, "575 397 807 42358\n130007669 ;\n")).to eq('57539780742358,130007669')
  end

  it 'refuses a list without any item' do
    expect(refusal_of(:list, ' , ; ')).to eq(:blank)
  end
end
