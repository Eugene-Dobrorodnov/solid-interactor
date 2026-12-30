# frozen_string_literal: true

module SolidInteractor
  module Validators
    # Base class for SolidInteractor input validators.
    # Subclasses implement #validate! and raise an error when validation fails.
    class Base
      def validate!
        raise NotImplementedError, "#{self.class} must implement #validate!"
      end
    end
  end
end
