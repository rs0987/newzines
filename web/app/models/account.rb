# frozen_string_literal: true

class Account < ApplicationRecord
  include UsernameAuthenticatable

  has_one :writer, dependent: :destroy
end
