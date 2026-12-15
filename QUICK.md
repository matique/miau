# Miau

*Miau* is a lightweight, convention-driven authorization gem
for Ruby on Rails.

It uses plain Ruby policy classes,
automatically inferred policies and actions,
and two simple helpers: `authorize!` and `allowed?`.

## Installation

Add Miau to your Gemfile:

~~~ruby
gem "miau"
~~~

Include it in your application controller:

~~~ruby
class ApplicationController < ActionController::Base
  include Miau

  def miau_user
    current_user
  end
end
~~~

`miau_user` must return the currently authenticated user.

## Policies

Create a policy in app/policies, corresponding to your controller:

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
    user.admin? || resource.user == user
  end

  def destroy
    user.admin?
  end
end
~~~

Every policy inherits from `ApplicationPolicy` and has access to:

Attribute  | Description
:------    | :------
`user`     | The current user.
`resource` | The resource being authorized.
`action`   | The authorization action being evaluated.


## Authorization

Call `authorize!` in your controller:

~~~ruby
class PostsController < ApplicationController
  def update
    @post = Post.find(params[:id])
    authorize! @post

    @post.update!(post_params)
  end
end
~~~

*Miau* automatically infers the policy from the controller
and the authorization action from the current request.

For example, `PostsController#update` uses `PostsPolicy#update`:

- Successful authorization allows execution to continue.
- Denied authorization raises `Miau::NotAuthorizedError`.
- Missing or invalid policies
  and undefined actions raise `Miau::NotDefinedError`.

## View checks

Use `allowed?` to conditionally display elements:

~~~ruby
<% if allowed?(@post, action: :update) %>
  <%= link_to "Edit", edit_post_path(@post) %>
<% end %>
~~~

`allowed?` returns `true` or `false` without raising
an exception for denied access.

It does not replace server-side authorization with `authorize!`.

## Custom authorization context

You can explicitly specify the policy and action:

~~~ruby
authorize! article, policy: :posts, action: :show

allowed? article, policy: :posts, action: :show
~~~

Namespaced policies follow the controller namespace:

| Controller  |    Policy |
| :---------- | :------- |
| PostsController        | PostsPolicy        |
| PostsController        | PostsPolicy        |
| Admin::PostsController | Admin::PostsPolicy |

## Controller-wide authorization

To apply one authorization rule to every action in a controller:

~~~ruby
class AdminController < ApplicationController
  before_action :authorize_controller!
end

Define the corresponding policy method:

~~~ruby
class AdminPolicy < ApplicationPolicy
  def controller
    user.admin?
  end
end
~~~

## Verification

To detect controller actions that forget to authorize:

~~~ruby
class ApplicationController < ActionController::Base
  include Miau

  after_action :verify_authorized
end
~~~

Actions that intentionally skip authorization can exclude this callback:

~~~ruby
skip_after_action :verify_authorized, only: :index
~~~ruby

Verification detects whether a successful explicit authorization
was performed.
It does not validate whether the correct resource or action was authorized.
