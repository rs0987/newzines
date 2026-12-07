# frozen_string_literal: true

class Studios::Dashboard::MyReviewingPagesController < Studios::BaseController
  def index
    @pages = policy_scope([:studios, Page])
               .reviewing
               .where(zine: @studio.zines.where(editor: @studio_membership.writer))
               .includes(:zine, writer: :account)
               .order(:id)
  end
end
