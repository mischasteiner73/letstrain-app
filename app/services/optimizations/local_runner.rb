# frozen_string_literal: true

require 'open3'

module Optimizations
  # Runs the optimizer jar on this machine. Another runner (e.g. a remote machine) can replace it later,
  # it only has to answer to #solve.
  class LocalRunner
    Result = Data.define(:success, :schedule_yaml, :log)

    def initialize(jar_path: Rails.configuration.x.optimizer.jar_path)
      @jar_path = jar_path
    end

    def solve(input_yaml)
      run('-s', input_yaml)
    end

    # Scores the seats as they are, without changing them.
    def evaluate(input_yaml)
      run('-e', input_yaml)
    end

    private

    attr_reader :jar_path

    def run(mode, input_yaml)
      Dir.mktmpdir('letstrain-optimizer') do |directory|
        input = File.join(directory, 'input.yml')
        File.write(input, input_yaml)
        _stdout, stderr, status = Open3.capture3('java', '-jar', jar_path.to_s, mode, '-y', input, '-o', directory)

        Result.new(success: status.success?, schedule_yaml: read(directory, 'schedule.yml'),
                   log: read(directory, 'letstrain-optimizer.log').presence || stderr)
      end
    end

    def read(directory, name)
      path = File.join(directory, name)
      File.exist?(path) ? File.read(path) : nil
    end
  end
end
