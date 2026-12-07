# frozen_string_literal: true

class Admin::BaseController < ApplicationController
  layout "admin_with_menu"

  before_action :authenticate_administrator!
  after_action :verify_pundit_authorization

  rescue_from Pundit::NotAuthorizedError, with: :administrator_not_authorized

  private

  def pundit_user
    current_administrator
  end

  def verify_pundit_authorization
    if action_name == "index"
      verify_policy_scoped
    else
      verify_authorized
    end
  end

  def administrator_not_authorized
    # 元の画面へリダイレクトすると、ブラウザの戻るで開き直したときに、同じ URL へのリダイレクトが繰り返されるので、render を使う
    render "admin/errors/forbidden", status: :forbidden
  end
end
