# frozen_string_literal: true

# The rules of the optimizer. A team switches the rules on and sets weight, level and tolerance.
attribute_names = %i[default_level can_change_level min_weight max_weight default_weight default_tolerance order_no]

{
  personUnavailable: ['hard', true, 1, 1000, 1, nil, 1],
  personNotDoubleBooked: ['hard', false, 1, 1000, 1, nil, 2],
  seatsPerPerson: ['soft', false, 1, 1000, 100, nil, 3],
  playWithEverybody: ['soft', false, 1, 1000, 1, 1, 4],
  spreadOverSeason: ['soft', false, 1, 1000, 1, 1, 5]
}.each do |name_id, attribute_values|
  optimization_rule = OptimizationRule.find_or_initialize_by(name_id:)
  optimization_rule.update!(attribute_names.zip(attribute_values).to_h)
end
