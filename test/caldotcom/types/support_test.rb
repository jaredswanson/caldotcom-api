# frozen_string_literal: true

require 'test_helper'

module Caldotcom
  module Types
    class SupportTest < Minitest::Test
      def test_define_appends_raw_as_last_member
        klass = Support.define(:name, :email)

        assert_equal %i[name email raw], klass.members
      end

      def test_define_returns_class_responding_to_from_h
        klass = Support.define(:name, :email)

        assert_respond_to klass, :from_h
      end

      def test_from_h_normalizes_camel_case_keys
        klass = Support.define(:phone_number)

        instance = klass.from_h({ phoneNumber: '555' })

        assert_equal '555', instance.phone_number
      end

      def test_from_h_preserves_raw
        klass = Support.define(:name, :email)
        hash = { name: 'Ada', 'workEmail' => 'ada@example.com' }

        instance = klass.from_h(hash)

        assert_equal 'Ada', instance.name
        assert_equal hash, instance.raw
      end

      def test_from_h_fills_missing_keys_with_nil
        klass = Support.define(:name, :email)

        instance = klass.from_h({ name: 'Ada' })

        assert_nil instance.email
      end

      def test_from_h_passes_through_extra_kwargs
        klass = Support.define(:name, :api_version)

        instance = klass.from_h({ name: 'Ada' }, api_version: 'v2')

        assert_equal 'v2', instance.api_version
      end
    end
  end
end
