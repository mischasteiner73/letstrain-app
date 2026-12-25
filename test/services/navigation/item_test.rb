# frozen_string_literal: true

require 'test_helper'

module Navigation
  class ItemTest < ActiveSupport::TestCase
    test 'is active when a child is active' do
      parent = Item.new(label: 'parent') << Item.new(label: 'child', path: '/child', active: true)

      assert_predicate parent, :active?
    end

    test 'is inactive without active children' do
      parent = Item.new(label: 'parent') << Item.new(label: 'child', path: '/child')

      assert_not parent.active?
    end

    test 'uses the path of the first child when it has no own path' do
      parent = Item.new(label: 'parent') << Item.new(label: 'a', path: '/a') << Item.new(label: 'b', path: '/b')

      assert_equal '/a', parent.path_to_use
    end

    test 'own path wins over children' do
      parent = Item.new(label: 'parent', path: '/own') << Item.new(label: 'a', path: '/a')

      assert_equal '/own', parent.path_to_use
    end

    test 'active_child returns the active child' do
      active = Item.new(label: 'b', path: '/b', active: true)
      parent = Item.new(label: 'parent') << Item.new(label: 'a', path: '/a') << active

      assert_equal active, parent.active_child
    end
  end
end
