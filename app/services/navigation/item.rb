# frozen_string_literal: true

module Navigation
  class Item
    attr_reader :label, :children

    def initialize(label:, path: nil, active: false, access: nil)
      @label = label
      @path = path
      @active = active
      @access = access
      @children = []
    end

    def <<(child)
      children << child
      self
    end

    def active?
      @active || children.any?(&:active?)
    end

    # Without an access check an item is accessible; with children at least one of them has to be.
    def access?
      (@access.nil? || @access.call) && (children.empty? || children.any?(&:access?))
    end

    def accessible_children
      children.select(&:access?)
    end

    def path_to_use
      @path || accessible_children.first&.path_to_use
    end

    def active_child
      accessible_children.find(&:active?)
    end
  end
end
