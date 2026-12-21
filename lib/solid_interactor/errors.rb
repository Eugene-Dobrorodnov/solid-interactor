# frozen_string_literal: true

module SolidInteractor
  class Error < StandardError; end

  class InputsMutationError < Error; end
  class InputTypeError < Error; end
  class OutputTypeError < Error; end
  class InputInclusionError < Error; end
  class MissingInputError < Error; end
  class InvalidInputOptionError < Error; end
  class InvalidOutputOptionError < Error; end
  class UnknownInputError < Error; end
end
