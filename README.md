# SolidInteractor

Lightweight, zero-runtime-dependency implementation of the Interactor pattern for Ruby. Organizes complex business logic into single-purpose, composable service objects with a clear input/output contract.

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'solid_interactor'
```

And then execute:

    $ bundle install

Or install it yourself as:

    $ gem install solid_interactor

## Usage

Include `SolidInteractor` in your service class, declare its contract, and implement `#call`:

```ruby
class SearchArticles
  include SolidInteractor

  inputs :keyword
  input :limit, required: true, type: Integer
  input :published, default: true

  outputs :scope, :total

  def call
    outputs.scope = Article.where(published: inputs.published)

    if inputs.keyword
      outputs.scope = outputs.scope.where("title ILIKE ?", "%#{inputs.keyword}%")
    end

    outputs.scope = outputs.scope.limit(inputs.limit)
    outputs.total = outputs.scope.count
  end
end
```

Invoke the service with `.call` and access declared outputs directly on the result:

```ruby
result = SearchArticles.call(keyword: "ruby", limit: 5)
result.scope # => ActiveRecord::Relation
result.total # => 42
```

## Inputs

Inputs without options can be declared together:

```ruby
inputs :keyword, :sort
```

Or one at a time:

```ruby
input :keyword
input :sort
```

Use `input` with options when an input needs validation or a default:

* `required: true` — raises a validation error when the argument is omitted or `nil`.
* `type: ClassName` — validates that the supplied value is an instance of the specified class. A list such as `[Integer, Float]` accepts an instance of any listed class. Missing and `nil` values are not type-checked.
* `in: values` — validates that the supplied value is included in the given collection. Missing and `nil` values are allowed.
* `default: value_or_proc` — sets a fallback value or evaluates a proc when the input is missing or `nil`.

Options can be combined:

```ruby
input :limit, required: true, type: Integer
input :role, in: ['admin', 'user'], required: true, type: String
```

The `inputs` object is frozen before `#call` runs. Attempting to reassign or mutate an input attribute inside the interactor raises `SolidInteractor::InputsMutationError`:

```ruby
def call
  inputs.limit = 20 # => raises SolidInteractor::InputsMutationError: inputs are read-only
end
```

## Outputs

Outputs without options can be declared together:

```ruby
outputs :scope, :total
```

Or one at a time:

```ruby
output :scope
output :total
```

Use `output` with `type` to declare a typed output. It accepts a class or a list of classes, and validates non-`nil` values after `#call`; an output left unset remains `nil`:

```ruby
output :total, type: Integer
```

Outputs are assigned during `#call`. Output declarations and their types are inherited, and a subclass can override a parent's output type.

```ruby
def call
  outputs.total = 42
end
```

## Inheritance

Interactor subclasses inherit their parent's input and output declarations, validation rules, and input defaults. A child can extend the inherited contract and override inherited defaults, types, or inclusion rules by redeclaring them. Required input rules remain in force in subclasses. This supports flexible service hierarchies in the spirit of **SOLID**.

## Organizer

`SolidInteractor` intentionally has no `Organizer` entity, to avoid magic. When you need to combine services into one workflow, create a regular interactor and call the other services from its `#call` method using plain Ruby:

```ruby
class PlaceOrder
  include SolidInteractor

  input :cart, required: true
  outputs :order, :payment

  def call
    ActiveRecord::Base.transaction do
      order = CreateOrder.call(cart: inputs.cart).order
      payment = CapturePayment.call(order: order).payment
    end

    outputs.order = order
    outputs.payment = payment
  end
end
```

There is no `context.fail!` mechanism. Services use standard Ruby exceptions instead: if `CapturePayment` raises an application error such as `InsufficientFundsError`, it immediately interrupts the workflow. When the exception escapes the `ActiveRecord::Base.transaction` block, ActiveRecord rolls back the transaction. Handle the error at the application boundary, for example with `rescue_from` in `ApplicationController`, instead of checking `result.failure?` after each step.

## Framework Independence

The gem has no runtime dependencies and does not require Rails. The same interactors can be used in a Rails monolith, Sinatra, Hanami, or background workers. Framework-specific features, such as the ActiveRecord transaction in the example above, remain optional and are provided by the application.

## Errors

All exceptions inherit from `SolidInteractor::Error`:

* `SolidInteractor::MissingInputError` — required input is missing or `nil`.
* `SolidInteractor::UnknownInputError` — undeclared input key passed to `.call`.
* `SolidInteractor::InputTypeError` — input value does not match the expected `type:`.
* `SolidInteractor::OutputTypeError` — output value does not match the expected `type:`.
* `SolidInteractor::InputInclusionError` — input value is not included in the expected `in:`.
* `SolidInteractor::InputsMutationError` — attempt to modify `inputs` inside `#call`.
* `SolidInteractor::InvalidInputOptionError` — unknown option passed to `input` DSL.
* `SolidInteractor::InvalidOutputOptionError` — unknown option passed to `output` DSL.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
