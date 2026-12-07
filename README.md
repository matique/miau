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
  are the current controller and request.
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
    user.admin? && resource.published?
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

By default, *Miau* automatically determines:

- The policy from the current controller (`params[:controller]`).
- The authorization method from the current action (`params[:action]`).
- The current user from the configured user provider (`miau_user`).
- The resource from the object passed to authorize!.

For example, calling `authorize! @post` from `PostsController#update`
resolves to:

~~~ruby
PostsPolicy.new.update
~~~

The policy receives the current `user`, `resource`, and `action`
before its authorization method is executed.

If the policy method returns false,
*Miau* raises `Miau::NotAuthorizedError`.

If the policy is missing, invalid, or the authorization method
cannot be found,
*Miau* raises `Miau::NotDefinedError`.

### 4. Check authorization in views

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
not as a replacement for controller authorization.

### 5. Define the base policy

*Miau* includes `ApplicationPolicy` base class to provide
a common interface for your application-specific policies.

~~~ruby
# app/policies/application_policy.rb

class ApplicationPolicy
  attr_accessor :user, :resource, :action

  # ...
end
~~~

Your application-specific policies inherit from this class.

## Internals

### Current user

*Miau* retrieves the current user through the `miau_user`.

By default:

~~~ruby
def miau_user
  current_user
end
~~~

Override this method if your application uses
a different authentication mechanism:

~~~ruby
# app/controllers/application_controller.rb

class ApplicationController < ActionController::Base
  include Miau

  def miau_user
    current_user
  end

end
~~~

### Policy and action inference

*Miau* follows Rails conventions to determine which policy
and authorization method to use.

By default:

- The policy is inferred from `params[:controller]`.
- The authorization method is inferred from `params[:action]`.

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

### Authorization lifecycle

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
     +------ missing ---> NotDefinedError
~~~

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

If an action finishes without successfully calling `authorize!`
or authorize_controller!,
*Miau* raises `Miau::AuthorizationNotPerformedError`.

This helps prevent controller actions from accidentally
skipping authorization.

Verification records whether at least one authorization
succeeded during the action.
It does not track individual resources
or guarantee that every operation was authorized.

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

*Miau* evaluates this method before the controller action executes.

Controller-wide authorization can be combined
with action-specific authorization when needed.

## Reusable Authorization Rules

When multiple actions share the same authorization rule,
*Miau* allows you to reuse policy methods.

Instead of duplicating methods:

~~~ruby
class PostsPolicy < ApplicationPolicy
  def new
    user.admin? && Time.current.monday?
  end

  def create
    user.admin? && Time.current.monday?
  end

  def edit
    user.admin? && Time.current.monday?
  end
end
~~~

Use the `miau` helper:

~~~ruby
class PostsPolicy < ApplicationPolicy
  miau %i[create edit], :new

  def new
    user.admin? && Time.current.monday?
  end
end
~~~

Both `create` and `edit` now use the authorization rule defined by `new`.

You can also associate multiple methods with one action:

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

All registered conditions must return truthy values
for authorization to succeed.

## Plain Old Ruby Objects (PORO)

*Miau* policies are ordinary Ruby objects.

This means you can use familiar Ruby features:

- Inheritance
- Encapsulation
- Method visibility
- Reusable authorization rules
- Method generation
- Included modules

There is no complicated DSL or centralized permission configuration.

## Security considerations

*Miau* distinguishes between authorization checks
and authorization enforcement.

- `allowed?` evaluates a policy and returns a boolean.
- `authorize!` enforces the authorization decision
  by raising `Miau::NotAuthorizedError` when access is denied.
- Undefined policies and authorization actions raise `Miau::NotDefinedError`.
- Invalid policy classes raise `Miau::NotDefinedError`.
- Policy actions must be public methods.
- Policy instances are created independently for each authorization check.
- `verify_authorized` can be used to detect controller actions
  that did not successfully perform authorization.

A successful authorization check only establishes permission
for the policy action and resource that were evaluated.

Applications remain responsible for ensuring that
the correct resource and action are authorized.

Authorization checks should always be enforced in controllers
or another trusted server-side boundary.

Conditional view rendering with `allowed?` is NOT a substitute
for authorization enforcement.

## Philosophy

*Miau* is built around a simple idea:

**Authorization should be explicit, predictable, and easy to understand.**

Rather than introducing another abstraction layer,
*Miau* lets you express authorization rules using the Ruby you already know.

Simple policies. Explicit rules. No unnecessary magic.

## Compatibility

| Version | Rails |
| :----   | :---- |
| 2.+     | 8+    |
| 1.1.16  | Older versions |

Version 2.0 introduces the following breaking changes:

- `authorize?` renamed to `allowed?`

## License

Copyright (c) 2021-2026 Dittmar Krall (www.matiq.com).

Released under the [MIT license](https://opensource.org/licenses/MIT).
