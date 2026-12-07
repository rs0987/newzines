# frozen_string_literal: true

class Admin::InvitationPolicy < Admin::ApplicationPolicy
  def cancel?
    update?
  end
end
