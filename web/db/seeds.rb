# frozen_string_literal: true

# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# 開発環境で管理者サイトにログインするための管理者
if Rails.env.development?
  Administrator.find_or_create_by!(username: "admin") do |administrator|
    administrator.password = "password12345678"
    administrator.role = :editor
  end
end
