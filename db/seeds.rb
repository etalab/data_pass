seeds = Seeds.new
seeds.flushdb
seeds.perform

Seeds::Sandbox.new.perform
