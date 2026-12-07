# frozen_string_literal: true

class Studios::Dashboard::MyDraftPagesController < Studios::BaseController
  def index
    @pages = policy_scope([:studios, Page])
               .draft
               .where(zine: @studio.zines, writer: @studio_membership.writer)
               .includes(:zine)
               .order(:id)
  end
end
