# frozen_string_literal: true

require 'spec_helper'

class WithoutCallDummyService
  include SolidInteractor
end

class InheritedWithoutCallDummyService < WithoutCallDummyService; end
class InheritedFromChainWithoutCallDummyService < InheritedWithoutCallDummyService; end

class WithoutOutputsDummyService
  include SolidInteractor

  def call; end
end

class InheritedWithoutOutputsDummyService < WithoutOutputsDummyService; end
class InheritedFromChainWithoutOutputsDummyService < InheritedWithoutOutputsDummyService; end

class WithInvalidInputOptions
  include SolidInteractor

  input :value, invalid_param: true

  def call; end
end

class InheritedWithInvalidInputOptions < WithInvalidInputOptions; end
class InheritedFromChainWithInvalidInputOptions < InheritedWithInvalidInputOptions; end

class DummyService
  include SolidInteractor

  inputs :param_1, :param_2
  input :default_param, default: 'DEFAULT_VALUE'
  input :required_param, required: true

  outputs :result, :default_input, :all_inputs

  def call
    outputs.all_inputs = inputs
    outputs.default_input = inputs.default_param
    outputs.result = 'RESULT'
  end
end

class InheritedDummyService < DummyService; end
class InheritedFromChainDummyService < InheritedDummyService; end

class OverrideParentService
  include SolidInteractor

  input :per_page, default: 10

  outputs :per_page

  def call
    outputs.per_page = inputs.per_page
  end
end

class OverrideChildService < OverrideParentService
  input :per_page, default: 50
end

class OverrideGrandchildService < OverrideChildService; end

class MutatingInputsService
  include SolidInteractor

  input :value, default: 'DEFAULT'

  def call
    inputs.value = 'CHANGED'
  end
end

class MutatingFrozenObjectService
  include SolidInteractor

  def call
    [].freeze << 'item'
  end
end

class TypedInputsService
  include SolidInteractor

  input :page, type: Integer
  input :flag, type: [TrueClass, FalseClass]

  outputs :page, :flag

  def call
    outputs.page = inputs.page
    outputs.flag = inputs.flag
  end
end

class InheritedTypedInputsService < TypedInputsService; end

class TypedOutputsService
  include SolidInteractor

  output :result, type: Integer

  def call
    outputs.result = 42
  end
end

class InheritedTypedOutputsService < TypedOutputsService; end

class InvalidTypedOutputsService < TypedOutputsService
  def call
    outputs.result = 'not an integer'
  end
end

class OverriddenTypedOutputsService < TypedOutputsService
  output :result, type: String

  def call
    outputs.result = 'valid'
  end
end

class WithInvalidOutputOptions
  include SolidInteractor

  output :value, invalid_param: true

  def call; end
end

class IncludedInputsService
  include SolidInteractor

  input :status, in: %w[draft published]
  outputs :status

  def call
    outputs.status = inputs.status
  end
end

class InheritedIncludedInputsService < IncludedInputsService; end

class CombinedInputOptionsService
  include SolidInteractor

  input :item, in: [1, 2], required: true, type: Integer
  outputs :item

  def call
    outputs.item = inputs.item
  end
end

describe SolidInteractor do
  shared_examples 'common interactor logic' do
    let(:params) do
      {
        param_1: 'PARAM_1',
        param_2: 'PARAM_2',
        default_param: 'DEFAULT',
        required_param: 'REQUIRED_VALUE'
      }
    end

    it 'set all symbolize inputs' do
      result = subject.call(params).all_inputs

      params.each do |key, value|
        expect(result[key]).to eq(value)
      end
    end

    it 'set all stringify inputs' do
      stringify_params = params.each_with_object({}) { |(k, v), result| result[k.to_s] = v }
      result = subject.call(stringify_params).all_inputs

      params.each do |key, value|
        expect(result[key]).to eq(value)
      end
    end

    it 'set all named inputs' do
      result = subject.call(**params).all_inputs

      params.each do |key, value|
        expect(result[key]).to eq(value)
      end
    end

    it 'set default value' do
      expect(subject.call(required_param: 'value').default_input).to eq('DEFAULT_VALUE')
    end

    it 'returns correct result' do
      expect(subject.call(required_param: 'value').result).to eq('RESULT')
    end

    it 'returns outputs as Struct' do
      expect(subject.call(required_param: 'value').is_a?(Struct)).to eq(true)
    end

    it "returns 'nil' without 'outputs'" do
      expect(WithoutOutputsDummyService.call).to eq(nil)
    end

    it "returns 'nil' without 'outputs' inherited" do
      expect(InheritedFromChainWithoutOutputsDummyService.call).to eq(nil)
    end

    context 'raises error' do
      it 'without call method' do
        expect { WithoutCallDummyService.call }.to raise_error(NoMethodError)
      end

      it 'without call method inherited' do
        expect { InheritedFromChainWithoutCallDummyService.call }.to raise_error(NoMethodError)
      end

      it 'without required inputs' do
        expect { subject.call }.to raise_error(SolidInteractor::MissingInputError)
      end

      it 'with nil required inputs' do
        expect { subject.call(required_param: nil) }.to raise_error(SolidInteractor::MissingInputError)
      end

      it 'with invalid inputs' do
        expect { subject.call(invalid_param: 'invalid') }.to raise_error(SolidInteractor::UnknownInputError)
      end

      it 'builds the unknown input message from the error fields' do
        expect { subject.call(invalid_param: 'invalid') }
          .to raise_error(SolidInteractor::UnknownInputError, 'Unknown inputs: invalid_param')
      end

      it 'with invalid inputs options' do
        expect { WithInvalidInputOptions.call(value: 'value') }.to raise_error(SolidInteractor::InvalidInputOptionError)
      end

      it 'with invalid inputs options inherited' do
        expect do
          InheritedFromChainWithInvalidInputOptions.call(value: 'value')
        end.to raise_error(SolidInteractor::InvalidInputOptionError)
      end
    end
  end

  context 'common interactor logic' do
    subject { DummyService }

    it_behaves_like 'common interactor logic'
  end

  context 'inheritance from chain of superclasses' do
    subject { InheritedFromChainDummyService }

    it_behaves_like 'common interactor logic'
  end

  context 'when a service tries to change inputs' do
    it 'raises InputsMutationError' do
      expect { MutatingInputsService.call }.to raise_error(SolidInteractor::InputsMutationError)
    end

    it 'keeps FrozenError for objects that are not inputs' do
      expect { MutatingFrozenObjectService.call }.to raise_error(FrozenError)
    end
  end

  context 'when inputs have a type' do
    it 'accepts a value of the expected type' do
      expect(TypedInputsService.call(page: 1).page).to eq(1)
    end

    it 'accepts any of the listed types' do
      expect(TypedInputsService.call(flag: false).flag).to eq(false)
      expect(TypedInputsService.call(flag: true).flag).to eq(true)
    end

    it 'skips validation for missing values' do
      expect { TypedInputsService.call }.not_to raise_error
    end

    it 'raises InputTypeError for a value of another type' do
      expect { TypedInputsService.call(page: '1') }
        .to raise_error(SolidInteractor::InputTypeError, /page must be Integer/)
      expect { TypedInputsService.call(flag: 'yes') }
        .to raise_error(SolidInteractor::InputTypeError, /TrueClass or FalseClass/)
    end

    it 'validates types for inherited services' do
      expect { InheritedTypedInputsService.call(page: '1') }
        .to raise_error(SolidInteractor::InputTypeError)
    end
  end

  context 'when outputs have a type' do
    it 'accepts values of the expected type' do
      expect(TypedOutputsService.call.result).to eq(42)
    end

    it 'raises OutputTypeError for a value of another type' do
      expect { InvalidTypedOutputsService.call }
        .to raise_error(SolidInteractor::OutputTypeError, /result must be Integer/)
    end

    it 'validates inherited output types' do
      expect(InheritedTypedOutputsService.call.result).to eq(42)
      invalid_subclass = Class.new(InheritedTypedOutputsService) do
        def call
          outputs.result = 'wrong'
        end
      end

      expect { invalid_subclass.call }.to raise_error(SolidInteractor::OutputTypeError)
    end

    it 'allows a subclass to override an inherited output type' do
      expect(OverriddenTypedOutputsService.call.result).to eq('valid')
    end

    it 'skips validation for nil output values' do
      klass = Class.new do
        include SolidInteractor

        output :result, type: Integer

        def call; end
      end

      expect { klass.call }.not_to raise_error
    end

    it 'rejects unknown output options' do
      expect { WithInvalidOutputOptions.call }
        .to raise_error(SolidInteractor::InvalidOutputOptionError)
    end
  end

  context 'when inputs have an inclusion' do
    it 'allows combining inclusion and required options' do
      expect(CombinedInputOptionsService.call(item: 1).item).to eq(1)
      expect { CombinedInputOptionsService.call }.to raise_error(SolidInteractor::MissingInputError)
      expect { CombinedInputOptionsService.call(item: 3) }
        .to raise_error(SolidInteractor::InputInclusionError)
      expect { CombinedInputOptionsService.call(item: '3') }
        .to raise_error(SolidInteractor::InputTypeError)
    end

    it 'accepts a value in the inclusion collection' do
      expect(IncludedInputsService.call(status: 'published').status).to eq('published')
    end

    it 'skips validation for missing values' do
      expect { IncludedInputsService.call }.not_to raise_error
    end

    it 'raises InputInclusionError for a value outside the inclusion collection' do
      expect { IncludedInputsService.call(status: 'archived') }
        .to raise_error(SolidInteractor::InputInclusionError, /status must be included/)
    end

    it 'validates inclusions for inherited services' do
      expect { InheritedIncludedInputsService.call(status: 'archived') }
        .to raise_error(SolidInteractor::InputInclusionError)
    end
  end

  it 'evaluates default lambda on every call' do
    counter = 0

    klass = Class.new do
      include SolidInteractor

      input :seq, default: -> { counter += 1 }
      outputs :seq

      def call
        outputs.seq = inputs.seq
      end
    end

    expect(klass.call.seq).to eq(1)
    expect(klass.call.seq).to eq(2)
  end

  it "allows false for required inputs" do
    klass = Class.new do
      include SolidInteractor

      input :flag, required: true, type: [TrueClass, FalseClass]
      outputs :flag

      def call
        outputs.flag = inputs.flag
      end
    end

    expect(klass.call(flag: false).flag).to be(false)
  end

  it "caches inputs and outputs Struct classes across calls" do
    klass = Class.new do
      include SolidInteractor

      input :x
      outputs :y

      def call
        outputs.y = inputs.x
      end
    end

    first_result = klass.call(x: 1)
    second_result = klass.call(x: 2)

    expect(first_result.class).to equal(second_result.class)
  end

  it "rejects invalid input type declarations" do
    klass = Class.new do
      include SolidInteractor

      input :value, type: "not a class"
    end

    expect { klass.call(value: "anything") }
      .to raise_error(SolidInteractor::InvalidInputTypeOptionError) { |error|
        expect(error.message).to eq("input value type must be a Class or an Array of Classes")
      }
  end

  it "rejects empty input type declaration arrays" do
    klass = Class.new do
      include SolidInteractor

      input :value, type: []
    end

    expect { klass.call(value: "anything") }
      .to raise_error(SolidInteractor::InvalidInputOptionError)
  end

  it "rejects invalid output type declarations" do
    klass = Class.new do
      include SolidInteractor

      output :value, type: "not a class"

      def call
      end
    end

    expect { klass.call }
      .to raise_error(SolidInteractor::InvalidOutputOptionError, /output value type/)
  end

  it "rejects input inclusions that do not support include?" do
    klass = Class.new do
      include SolidInteractor

      input :value, in: Object.new
    end

    expect { klass.call(value: "anything") }
      .to raise_error(SolidInteractor::InvalidInputInclusionOptionError) { |error|
        expect(error.message).to eq("input value in must respond to include?")
      }
  end

  it "raises an input type error" do
    expect { TypedInputsService.call(page: "1") }
      .to raise_error(SolidInteractor::InputTypeError, "page must be Integer, got String")
  end

  it "raises an output type error" do
    expect { InvalidTypedOutputsService.call }
      .to raise_error(SolidInteractor::OutputTypeError, "result must be Integer, got String")
  end

  it "raises an input inclusion error" do
    expect { IncludedInputsService.call(status: "archived") }
      .to raise_error(SolidInteractor::InputInclusionError, 'status must be included in ["draft", "published"]')
  end
end
