# frozen_string_literal: true

# Shows the state and the result of the latest optimization run of a season.
class OptimizationRunComponent < ViewComponent::Base
  def initialize(run:, can_evaluate: false)
    super()
    @run = run
    @can_evaluate = can_evaluate
  end

  def render?
    run.present?
  end

  private

  attr_reader :run, :can_evaluate

  def callout_type
    run.failed? || (run.finished? && !run.feasible) ? :alert : :notice
  end

  def message
    return t("optimization_run.#{run.state}") unless run.finished? && !run.feasible

    "#{t('optimization_run.finished')} #{t('optimization_run.infeasible')}"
  end

  # Grouped by rule, like the violation list in pia.
  def groups
    run.constraint_violations.by_severity.group_by(&:constraint_name).map do |name, violations|
      { label: t("optimization_run.constraints.#{name}", default: name), level: violations.first.level,
        score: violations.sum(&:score), violations: }
    end
  end

  def level_letter(level)
    t("optimization_run.levels.#{level}")
  end

  # The solver stops at its time limit, so a running solve can show how long it still takes at most.
  def countdown_ends_at
    return unless run.running? && run.kind_solve? && run.started_at

    run.started_at + Rails.configuration.x.optimizer.time_limit_seconds
  end

  def remaining_seconds
    [(countdown_ends_at - Time.current).ceil, 0].max
  end

  def show_evaluation?
    can_evaluate && run.finished?
  end

  def counts
    by_level = run.constraint_violations.group(:level).count
    %w[hard soft].index_with { |level| by_level.fetch(level, 0) }
  end

  def member_name(violation)
    member_names[violation.team_member_id]
  end

  def session_date(violation)
    session_dates[violation.training_session_id]
  end

  # The facts of a rule with more info, e.g. who a pair of members met how often or in which month.
  def detail_text(violation)
    details = violation.details
    if details['partnerId'].present?
      t('optimization_run.pair_details', partner: member_names[details['partnerId'].to_i], **target_details(details))
    elsif details['month'].present?
      t('optimization_run.month_details', month: month_name(details['month']), **target_details(details))
    end
  end

  def target_details(details)
    { value: details['value'], min: details['min'], max: details['max'] }
  end

  def month_name(month)
    I18n.l(Date.strptime(month, '%Y-%m'), format: '%B %Y')
  end

  def with_details?(group)
    group[:violations].any? { |violation| member_name(violation) || session_date(violation) }
  end

  def member_names
    @member_names ||= run.season.team.team_members.to_h { |member| [member.id, member.decorate.full_name] }
  end

  def session_dates
    @session_dates ||= run.season.training_sessions.to_h do |session|
      [session.id, I18n.l(session.starts_at.to_date, format: :numeric)]
    end
  end
end
