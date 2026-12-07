# frozen_string_literal: true

FactoryBot.define do
  factory :idea do
    studio
    writer { association(:studio_membership, studio:).writer }
  end
end
