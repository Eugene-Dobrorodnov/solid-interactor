# frozen_string_literal: true

module SolidInteractor
  module Validators
    class InputOptions < Base
      AVAILABLE_INPUT_OPTIONS = %i[required default type in].freeze
      
      def initialize(input_options)
        @input_options = input_options
      end

      def validate!
        invalid_options = @input_options.flat_map(&:values).flatten - AVAILABLE_INPUT_OPTIONS
        
        return if invalid_options.empty?

        raise InvalidInputOptionError.new(invalid_options: invalid_options)
      end
    end
  end
end
