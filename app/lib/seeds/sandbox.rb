class Seeds::Sandbox
  ENVIRONMENTS = %w[development sandbox].freeze

  def initialize(directory: Rails.root.join('db/seeds/sandbox'), output: $stdout)
    @directory = Pathname.new(directory)
    @output = output
  end

  def perform
    return unless ENVIRONMENTS.include?(Rails.env)

    scripts.each { |script| run(script) }
  end

  private

  attr_reader :directory, :output

  def scripts
    directory.glob('*.rb').sort_by { |script| script.basename.to_s }
  end

  def run(script)
    output.puts "[seeds:sandbox] #{script.basename}"
    load script.to_s, true
  rescue StandardError, ScriptError => e
    output.puts "[seeds:sandbox] #{script.basename} a échoué, script suivant : #{e.class} — #{e.message}"
  end
end
