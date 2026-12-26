# frozen_string_literal: true

# Adds a help icon next to an input: `f.input :field, help: 'template_id'`
module HelpComponent
  def help(_wrapper_options = nil)
    return unless options[:help]

    template.render(FieldHelpComponent.new(template_id: options[:help]))
  end
end

SimpleForm.include_component(HelpComponent)
