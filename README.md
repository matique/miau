# Miau

[![Gem Version](https://img.shields.io/gem/v/miau?color=168AFE&logo=rubygems&logoColor=FE1616)](https://rubygems.org/gems/miau)
[![Downloads](https://img.shields.io/gem/dt/miau?color=168AFE&logo=rubygems&logoColor=FE1616)](https://rubygems.org/gems/miau)
[![GitHub Build](https://img.shields.io/github/actions/workflow/status/matique/miau/rake.yml?logo=github)](https://github.com/matique/miau/actions/workflows/rake.yml)
[![Ruby Style Guide](https://img.shields.io/badge/code_style-standard-168AFE.svg)](https://github.com/standardrb/standard)
[![MIT License](https://img.shields.io/badge/license-MIT-168AFE.svg)](http://choosealicense.com/licenses/mit/)

*Miau* is a lightweight, convention-driven authorization gem
for Ruby on Rails.

Inspired by Pundit and Banken, *Miau* takes a straightforward approach
to authorization: plain Ruby policy classes, automatically inferred actions,
and very little configuration.

No complicated DSL. No unnecessary abstractions. Just Ruby.

### Features

- **Simple API:** Two main helpers, `authorize!` and `allowed?`.
- **Plain Ruby policies:** Authorization rules are ordinary Ruby methods.
- **Convention over configuration:** Policies and authorization actions
  are inferred from the current controller and request.
- **Flexible authorization:** Authorize individual resources
  or entire controllers.
- **Reusable rules:** Share authorization conditions
  between multiple actions.
- **Explicit behavior:** Missing policies, invalid policies,
  and failed authorization checks raise dedicated exceptions.

## Requirements

- Ruby >= 3.4
- Rails >= 8.1

## Installation

Add *Miau* to your application's Gemfile:

~~~ruby
gem "miau"
~~~

Then run:

~~~bash
bundle install
~~~

## Usage

### 1. Include Miau

Include the *Miau* module in your `ApplicationController`:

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
  def index
    user.admin?
  end

  def show
    user.admin? || resource.user == user
  end

  def create
    user.admin?
  end

  def update
    user.admin? || resource.published?
  end

  def destroy
    user.admin?
  end
end
~~~

Every policy has access to three attributes:

Attribute  | Description
:------    | :------
`user`     | The current user.
`resource` | The resource being authorized.
`action`   | The authorization action being evaluated.

### 3. Authorize controller actions

Call `authorize!` in your controller:

~~~ruby
# app/controllers/posts_controller.rb

class PostsController < ApplicationController
  def update
    authorize! @post

    # Perform update...
  end
end
~~~

By default, *Miau* automatically determines the authorization context:

- The policy from the current controller (`params[:controller]`).
- The authorization action from the current action (`params[:action]`).
- The current user from the configured user provider (`miau_user`).
- The resource from the object passed to authorize!.

For example, calling `authorize! @post` from `PostsController#update`
resolves to:

~~~ruby
PostsPolicy.new.update
~~~

The policy receives the current `user`, `resource`, and `action`
before its authorization action is executed.

If the policy method returns false,
*Miau* raises `Miau::NotAuthorizedError`.

If the policy is missing, invalid, or the authorization action
cannot be found,
*Miau* raises `Miau::NotDefinedError`.

### 4. Authorization lifecycle

~~~ruby
HTTP Request
     |
     v
PostsController#update
     |
     v
authorize!(@post)
     |
     v
PostsPolicy.new
     |
     v
Assign user, resource, action
     |
     v
PostsPolicy#update
     |
     +------ true ------> Continue
     |
     +------ false -----> NotAuthorizedError
     |
     +------ undefined -> NotDefinedError
~~~

### 5. Check authorization in views

Use `allowed?` to conditionally display content:

~~~ruby
<% if allowed?(@post, action: :update) %>
  <%= link_to "Edit", edit_post_path(@post) %>
<% end %>
~~~

`allowed?` returns:

- `true` when authorization succeeds.
- `false` when authorization is denied.

Unlike `authorize!`, it does not raise an exception
when a policy denies access.

However, missing policies, invalid policies,
and undefined authorization actions raise `Miau::NotDefinedError`.

**Important**: `allowed?` does not mark authorization as performed.
It is intended for conditional checks,
not as a replacement for server-side authorization.

### 6. Define the base policy

*Miau* provides `ApplicationPolicy` as the base class
for application policies.

You don't need to define it yourself.

All application policies should inherit from it:

~~~ruby
class PostsPolicy < ApplicationPolicy
  # ...
end
~~~

## Internals

### Current user

*Miau* expects applications to provide the current user through
the `miau_user` method.

Implement this method in your `ApplicationController`:

~~~ruby
class ApplicationController < ActionController::Base
  include Miau

  def miau_user
    current_user
  end
end
~~~

The method should return the currently authenticated user.
Adapt its implementation to your application's authentication mechanism.

### Policy and action inference

*Miau* follows Rails conventions to determine which policy
and authorization action to use.

By default:

- The policy is inferred from `params[:controller]`.
- The authorization action is inferred from `params[:action]`.

For example:

| Controller  |    Policy | Action |
| :---------- | :------- | :------- |
| PostsController#index         | PostsPolicy        | index |
| PostsController#show          | PostsPolicy        | show |
| Admin::PostsController#update | Admin::PostsPolicy | update |

Policies must inherit from `ApplicationPolicy`.

You generally don't need to specify the policy or action explicitly.

You can also explicitly specify the `resource`, `policy`, and `action`:

~~~ruby
authorize! article, policy: :posts, action: :show
~~~

This explicitly authorizes `article` using
the `show` method of `PostsPolicy`.

The same context options are available with `allowed?`:

~~~ruby
allowed? article, policy: :posts, action: :show
~~~

### Namespaced policies

*Miau* supports Rails controller namespaces
and expects policies to follow the same namespace structure.

Policy resolution respects the complete controller namespace
and does not fall back to policies defined in unrelated namespaces.

For example:

~~~ruby
# app/controllers/admin/posts_controller.rb

module Admin
  class PostsController < ApplicationController
    # ...
  end
end
~~~

The corresponding policy is:

~~~ruby
# app/policies/admin/posts_policy.rb

module Admin
  class PostsPolicy < ApplicationPolicy
    def update
      user.admin?
    end
  end
end
~~~

*Miau* resolves the policy from the controller's full namespace.

For example:

| Controller | Policy |
| :------    | :------ |
| PostsController | PostsPolicy |
| Admin::PostsController | Admin::PostsPolicy |
| Api::V1::PostsController | Api::V1::PostsPolicy |

The same convention applies when explicitly specifying a policy:

~~~ruby
authorize! @post, policy: :"admin/posts", action: :update
~~~

Policies must inherit from `ApplicationPolicy`.

## Advanced Usage

### Verify authorization

*Miau* provides `verify_authorized` to ensure that
an authorization check has been successfully performed
during a controller action.

~~~ruby
class ApplicationController < ActionController::Base
  include Miau

  after_action :verify_authorized
end
~~~

This helps prevent controller actions from accidentally
skipping authorization.

It does not track individual resources, authorization calls,
or whether every operation was authorized.

Verification records whether the most recent explicit authorization
attempt completed successfully during the controller action.

Each call to `authorize!` or `authorize_controller!` resets the
verification state before evaluating its authorization context.

A failed authorization attempt therefore cannot be masked by an
earlier successful authorization.

Calls to `allowed?` neither set nor reset verification state.

### Skipping verification

Some actions intentionally don't require authorization.

Use Rails callback skipping:

~~~ruby
class PostsController < ApplicationController
  skip_after_action :verify_authorized, only: :index
end
~~~

Skipping verification does not grant access or perform authorization.
It simply excludes the specified action from the verification callback.

### Handle authorization exceptions

*Miau* provides dedicated exceptions for different authorization failures:

- `Miau::NotDefinedError`
- `Miau::NotAuthorizedError`
- `Miau::AuthorizationNotPerformedError`
- `Miau::OverwriteError`

These exceptions can be handled in your application's
exception-handling chain:

~~~ruby
class ApplicationController < ActionController::Base
  include Miau

  rescue_from Miau::NotAuthorizedError do
    head :forbidden
  end
end
~~~

Adapt exception handling to your application's requirements.

### Authorize an entire controller

Sometimes every action in a controller requires the same authorization rule.

For example, an administration controller might only be accessible
to administrators.

*Miau* supports controller-wide authorization
through `authorize_controller!`:

~~~ruby
class AdminController < ApplicationController
  before_action :authorize_controller!
end
~~~

Define the `controller` method in the corresponding policy:

~~~ruby
class AdminPolicy < ApplicationPolicy
  def controller
    user.admin?
  end
end
~~~

`authorize_controller!` always executes the policy's public
`controller` method, regardless of the current request action.

The policy still receives the current request action
through its `action` attribute.

A successful check marks authorization as performed,
so it also satisfies `verify_authorized`.

Controller-wide authorization can be combined
with action-specific authorization when needed.

## Reusable Authorization Rules

When multiple authorization actions share the same rules,
*Miau* provides the `miau` helper to avoid duplication.

The helper generates authorization methods
that reuse existing policy methods.

### Share rules between actions

Use `miau` to associate multiple actions with the same condition:

~~~ruby
class PostsPolicy < ApplicationPolicy
  miau %i[create edit], :new

  def new
    user.admin? && Time.current.monday?
  end
end
~~~

Both `create` and `edit` now use the authorization rule defined by `new`.

### Combine multiple conditions

You can also define an action that requires multiple conditions:

~~~ruby
class PostsPolicy < ApplicationPolicy
  miau :destroy, %i[admin? owner?]

  def admin?
    user.admin?
  end

  def owner?
    resource.user == user
  end
end
~~~

All conditions must return truthy values for authorization to succeed.

Conditions are evaluated in declaration order.
Evaluation stops as soon as one returns a falsy value.

Generated actions are ordinary public instance methods
and can be used like any other policy method.

The `miau` helper follows the signature:

~~~ruby
miau(actions, conditions)
~~~

It does not introduce a separate authorization DSL.
It simply generates methods that combine existing Ruby methods.

## Security considerations

*Miau* distinguishes between authorization checks
and authorization enforcement.

- `allowed?` evaluates a policy and returns a boolean.
- `authorize!` enforces the authorization decision
  by raising `Miau::NotAuthorizedError` when access is denied.
- Undefined policies and authorization actions raise `Miau::NotDefinedError`.
- Invalid policy classes raise `Miau::NotDefinedError`.
- Policy instances are created independently for each authorization check.
- `verify_authorized` can be used to detect controller actions
  that did not successfully perform authorization.

Actions inherited from parent policies or supplied by included
modules are supported.

Private and protected methods cannot be used as authorization actions.

A successful authorization check establishes permission
only for the specific authorization action and resource evaluated.

Applications are responsible for ensuring that the correct
resource and action are authorized at every trusted
server-side entry point.

`verify_authorized` is a verification safeguard, not an authorization
mechanism by itself.

It only verifies that a successful explicit authorization call
was recorded. It cannot determine whether the correct resource
or authorization action was checked.

View-level checks using `allowed?` are intended for
conditional rendering and must never replace server-side
authorization enforcement.

## Philosophy

*Miau* policies are ordinary Ruby objects.

This means you can use familiar Ruby features:

- Inheritance
- Encapsulation
- Method visibility
- Reusable authorization rules
- Method generation
- Included modules

There is no complicated DSL or centralized permission configuration.

*Miau* is built around a simple idea:

**Authorization should be explicit, predictable, and easy to understand.**

Rather than introducing another abstraction layer,
*Miau* lets you express authorization rules using the Ruby you already know.

Simple policies. Explicit rules. No unnecessary magic.

## Compatibility

| Miau Version | Rails requirement |
| :----   | :---- |
| 2.x     | >= 8.1 |
| 1.1.16  | Earlier Rails versions |

## License

Copyright (c) 2021-2026 Dittmar Krall (www.matiq.com).

Released under the [MIT license](https://opensource.org/licenses/MIT).
