# frozen_string_literal: true

class Invitation < ApplicationRecord
  class NotPendingError < StandardError; end

  include HasUsername

  belongs_to :studio
  belongs_to :inviter_administrator, class_name: "Administrator", optional: true
  belongs_to :inviter_writer, class_name: "Writer", optional: true

  enum :role, { member: 0, owner: 1 }, default: :member, validate: true

  attr_reader :token

  validates :inviter, presence: true
  validate :username_not_reserved, on: :create

  before_create :issue_token
  before_create -> { self.expires_at = 7.days.from_now }

  scope :accepted, -> { where.not(accepted_at: nil) }
  scope :pending, -> { where(accepted_at: nil, canceled_at: nil).where(expires_at: Time.current..) }

  class << self
    def find_by_token(token)
      find_by(token_digest: digest(token))
    end

    def digest(token)
      Digest::SHA256.hexdigest(token)
    end
  end

  def status
    if accepted_at
      :accepted
    elsif canceled_at
      :canceled
    elsif expires_at.past?
      :expired
    else
      :pending
    end
  end

  def inviter
    inviter_administrator || inviter_writer
  end

  def inviter=(inviter)
    case inviter
    when Administrator
      self.inviter_administrator = inviter
    when Writer
      self.inviter_writer = inviter
    end
  end

  def inviter_username
    inviter_administrator&.username || inviter_writer&.account&.username
  end

  def pending?
    status == :pending
  end

  def cancel!
    update!(canceled_at: Time.current)
  end

  def accept(password:)
    account = Account.new(username:, password:)

    transaction do
      lock!
      raise NotPendingError unless pending?

      if account.save
        writer = Writer.create!(account:)
        studio.studio_memberships.create!(writer:, role:)
        update!(accepted_at: Time.current)
      end
    end

    account
  end

  private

  def issue_token
    @token = SecureRandom.urlsafe_base64(32)
    self.token_digest = self.class.digest(@token)
  end

  def username_not_reserved
    return if username.blank?

    reserved = Invitation.pending.or(Invitation.accepted).where(username:)
    errors.add(:username, :taken) if reserved.exists?
  end
end
