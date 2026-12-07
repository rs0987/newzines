# frozen_string_literal: true

class Studios::Dashboard::MyUnpublishedZinesController < Studios::BaseController
  def index
    @zines = policy_scope([:studios, @studio.zines])
               .where(editor: @studio_membership.writer, published_at: nil)
               .order(:id)
  end
end
