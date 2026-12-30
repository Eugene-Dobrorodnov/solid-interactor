# frozen_string_literal: true

module SolidInteractor
  module Validators
    class OutputOptions < Base
      AVAILABLE_OUTPUT_OPTIONS = %i[type].freeze
      
      def initialize(output_options)
        @output_options = output_options
      end

      def validate!
        invalid_options = @output_options.flat_map(&:values).flatten - AVAILABLE_OUTPUT_OPTIONS
        
        return if invalid_options.empty?

        raise InvalidOutputOptionError.new(invalid_options: invalid_options)
      end
    end
  end
end
