# Miau

[![Gem Version](https://img.shields.io/gem/v/miau?color=168AFE&logo=rubygems&logoColor=FE1616)](https://rubygems.org/gems/miau)
[![Downloads](https://img.shields.io/gem/dt/miau?color=168AFE&logo=rubygems&logoColor=FE1616)](https://rubygems.org/gems/miau)
[![GitHub Build](https://img.shields.io/github/actions/workflow/status/matique/miau/rake.yml?logo=github)](https://github.com/matique/miau/actions/workflows/rake.yml)
[![Ruby Style Guide](https://img.shields.io/badge/code_style-standard-168AFE.svg)](https://github.com/standardrb/standard)
[![MIT License](https://img.shields.io/badge/license-MIT-168AFE.svg)](http://choosealicense.com/licenses/mit/)

*Miau* is a lightweight, convention-driven authorization gem
for Ruby on Rails, inspired by Pundit and Banken.

Simple policies. Explicit rules. No unnecessary magic.

It provides a straightforward way to define and enforce authorization rules
through simple Ruby policy classes.

*Miau* helps you control which resources a user can access
and which actions they are allowed to perform,
without introducing unnecessary complexity or magic.

### Features

- Simple API: Two main helpers, `authorize!` and `authorized?`.
- Plain Ruby policies: Policies are ordinary Ruby classes.
- Convention over configuration: Policies and actions
  are inferred automatically.
- Flexible authorization: Authorize individual resources
  or entire controllers.
- Reusable rules: Support for inheritance, encapsulation,
  and method aliasing.
- Explicit behavior: Missing policies
  and failed authorization checks raise dedicated exceptions.

## Installation

Add *Miau* to your application's Gemfile:

~~~ruby
gem "miau"
~~~

Then run:

~~~ruby
bundle install
~~~

## Usage

### 1. Include Miau

Include the *Miau* module in your ApplicationController:

~~~ruby
# app/controllers/application_controller.rb

class ApplicationController < ActionController::Base
  include Miau
end
~~~

### 2. Define a policy

Policies are simple Ruby classes that inherit from `ApplicationPolicy`.

~~~ruby
# app/policies/posts_policy.rb

class PostsPolicy < ApplicationPolicy
  def update
    user.admin? && resource.published?
  end
end
~~~

Every policy has access to three attributes:

Attribute  | Description
:------    | :------
`user`     | The current user.
`resource` | The resource being authorized.
`action`   | The current controller action.

### 3. Authorize an action

Call `authorize!` in your controller:

~~~ruby
# app/controllers/posts_controller.rb

class PostsController < ApplicationController
  def update
    authorize!

    # Perform update...
  end
end
~~~

By default, *Miau* automatically infers:

- The policy from the current controller (`params[:controller]`).
- The authorization method from the current action (`params[:action]`).
- The current user from the configured user provider (`miau_user`).

If the corresponding policy returns false or cannot be found,
`authorize!` raises an exception.

### 4. Check authorization in views

Use `authorized?` to conditionally display content:

~~~ruby
<% if authorized? %>
  <%= link_to "Edit", edit_post_path(@post) %>
<% end %>
~~~

`authorized?` returns the value of the corresponding policy method
without raising an authorization exception.

View-level authorization checks should complement,
not replace, authorization in controllers.
Always enforce access restrictions on the server side.

### 5. Define the base policy

*Miau* includes `ApplicationPolicy`, which provides
the common interface for your policies.

~~~ruby
# app/policies/application_policy.rb

class ApplicationPolicy
  attr_reader :user, :resource, :action

  # ...
end
~~~

Your application-specific policies inherit from this class.

## Internals

### Current user

*Miau* retrieves the current user through the miau_user method.

You can override it to use your application's authentication mechanism:

~~~ruby
# app/controllers/application_controller.rb

class ApplicationController < ActionController::Base
  include Miau

def miau_user
  current_user
end
~~~

### Policy and action inference

*Miau* follows Rails conventions to determine which policy
and authorization method to use.

By default:

- The policy is inferred from `params[:controller]`.
- The authorization method is inferred from `params[:action]`.

For example, calling `authorize!` from `PostsController#update`
resolves to `PostsPolicy#update`.

You can also explicitly specify the resource, policy, and action:

~~~ruby
authorize! article, policy: :posts, action: :show
~~~

This explicitly authorizes `article` using the show method of `PostsPolicy`.

## Advanced Usage

### Verify authorization

*Miau* provides `verify_authorized` to check whether authorize!
has been called during a controller action.

You can integrate it using an `after_action` callback:

~~~ruby
class ApplicationController < ActionController::Base
  include Miau

  after_action { verify_authorized }

  def miau_user
    current_user
  end
end
~~~

This helps ensure that controller actions do not accidentally
skip authorization.

### Handle authorization exceptions

*Miau* provides dedicated exceptions for different authorization failures:

- `Miau::NotDefinedError`
- `Miau::NotAuthorizedError`
- `Miau::AuthorizationNotPerformedError`

These exceptions can be handled in your application's
exception-handling chain.

### Authorize an entire controller

Sometimes an entire controller requires authorization,
for example, when all actions require administrator privileges.

*Miau* supports this through `before_action :authorize_controller!`:

~~~ruby
class PostsController < ApplicationController
  before_action :authorize_controller!
end
~~~

Define the `controller` method in the corresponding policy:

~~~ruby
class PostsPolicy < ApplicationPolicy
  def controller
    user.is_admin?
  end
end
~~~

This allows you to enforce controller-wide authorization
while still supporting action-specific authorization rules.

## Keeping Policies DRY

*Miau* supports method aliasing through the `miau` helper.

When multiple actions share the same authorization rule,
you can avoid duplicating policy methods.

Instead of:

~~~ruby
class PostsPolicy < ApplicationPolicy
  def new
    user.admin? && Time.now.monday?
  end

  def create
    user.admin? && Time.now.monday?
  end

  def edit
    user.admin? && Time.now.monday?
  end
end
~~~

You can write:

~~~ruby
class PostsPolicy < ApplicationPolicy
  miau %i[create edit], :new

  def new
    user.admin? && Time.now.monday?
  end
end
~~~

Both `create` and `edit` now use the authorization rule defined by `new`.

## Plain Old Ruby Objects (PORO)

*Miau* is intentionally small.

Policy classes are just Plain Old Ruby Objects (POROs),
allowing you to benefit from the familiar features Ruby features:

- Inheritance
- Encapsulation
- Method aliasing
- Reusable authorization rules

There is no complicated DSL or hidden authorization machinery.

*Miau* simply provides a small set of helpers
and the Rails integration needed to make authorization straightforward.

## Philosophy

*Miau* is built around a simple idea:

**Authorization should be explicit, predictable, and easy to understand.**

Rather than introducing another abstraction layer,
Miau lets you express authorization rules using the Ruby you already know.

Simple policies. Explicit rules. No unnecessary magic.

## License

Copyright (c) 2021-2026 Dittmar Krall (www.matiq.com).

Released under the [MIT license](https://opensource.org/licenses/MIT).
