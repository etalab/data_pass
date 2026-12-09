class Molecules::PublicRegistry::LegalBasisText
  FOLD_ABOVE = 600
  MIN_HIDDEN = 400
  CUT_WINDOW = (200..600)
  LAST_SPACE_BEFORE = 400
  CLAUSE_END = /[;:](?= )/

  attr_reader :text

  def self.length_of(value)
    value.gsub(/\s+/, ' ').strip.length
  end

  def initialize(raw)
    @text = normalize(raw.to_s)
  end

  def folded?
    return false if cut.nil? || self.class.length_of(text) <= FOLD_ABOVE

    self.class.length_of(tail) >= MIN_HIDDEN
  end

  def head
    text[0...cut.first].rstrip
  end

  def tail
    text[cut.last..].lstrip
  end

  def head_ends_with_punctuation?
    head.match?(/[[:punct:]]\z/)
  end

  private

  def normalize(raw)
    lines = raw.gsub(/\r\n?/, "\n").split("\n").map { |line| line.gsub(/[ \t]+/, ' ').strip }
    lines.join("\n").gsub(/\n{3,}/, "\n\n").strip
  end

  def cut
    @cut ||= line_break_cut || clause_end_cut || space_cut
  end

  def line_break_cut
    index = last_index_in_window(/\n/)
    index && [index, index + 1]
  end

  def clause_end_cut
    index = last_index_in_window(CLAUSE_END)
    index && [index + 1, index + 1]
  end

  def space_cut
    index = indexes_of(/(?<!\.) /).rfind { |position| self.class.length_of(text[0...position]) < LAST_SPACE_BEFORE }
    index && [index, index + 1]
  end

  def last_index_in_window(pattern)
    indexes_of(pattern).rfind { |position| CUT_WINDOW.cover?(self.class.length_of(text[0...position]) + 1) }
  end

  def indexes_of(pattern)
    searched_start.enum_for(:scan, pattern).map { Regexp.last_match.begin(0) }
  end

  def searched_start
    text[0, (CUT_WINDOW.last * 2) + 2]
  end
end
