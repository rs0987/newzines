class Studios::BaseController < ApplicationController
  layout "studio_with_menu"

  before_action :authenticate_account!
  before_action :set_studio_membership
  after_action :verify_pundit_authorization

  rescue_from Pundit::NotAuthorizedError, with: :account_not_authorized

  private

    def pundit_user
      current_account
    end

    def set_studio_membership
      # コントローラーの policy_scope を使うと、すべてのアクションで呼んだ扱いになり、verify_policy_scoped で呼び忘れに気づけなくなるため使わない
      @studio_membership = Pundit.policy_scope!(current_account, [ :studios, StudioMembership ])
                             .joins(:studio)
                             .find_by!(writer: current_account.writer, studios: { slug: params.expect(:studio_slug) })
      @studio = @studio_membership.studio
    end

    def verify_pundit_authorization
      if action_name == "index"
        verify_policy_scoped
      else
        verify_authorized
      end
    end

    def account_not_authorized
      # 元の画面へリダイレクトすると、ブラウザの戻るで開き直したときに、同じ URL へのリダイレクトが繰り返されるので、render を使う
      render "studios/errors/forbidden", status: :forbidden
    end
end
