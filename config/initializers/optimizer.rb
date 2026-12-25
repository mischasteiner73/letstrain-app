# frozen_string_literal: true

# The jar of the Let's Train optimizer is copied into lib/optimization. OPTIMIZER_JAR overrides the path.
Rails.application.configure do
  config.x.optimizer.jar_path = ENV.fetch('OPTIMIZER_JAR',
                                          Rails.root.join('lib/optimization/letstrain-optimizer.jar').to_s)
  config.x.optimizer.time_limit_seconds = ENV.fetch('OPTIMIZER_TIME_LIMIT', 60).to_i
end
