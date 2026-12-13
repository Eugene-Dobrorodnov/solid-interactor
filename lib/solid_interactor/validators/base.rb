# frozen_string_literal: true

module SolidInteractor
  module Validators
    # Base class for SolidInteractor input validators.
    # Subclasses implement #call and raise an error when validation fails.
    class Base
      def self.call(...)
        new(...).call
      end

      def call
        raise NotImplementedError, "#{self.class} must implement #call"
      end
    end
  end
end
