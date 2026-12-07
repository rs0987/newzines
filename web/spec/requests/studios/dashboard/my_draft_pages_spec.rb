# frozen_string_literal: true

require "rails_helper"

RSpec.describe "スタジオサイトのダッシュボードの自分が担当の未完了のページ", type: :request do
  let(:studio) { create(:studio) }
  let(:writer) { create(:writer) }
  let(:zine) { create(:zine, studio:, editor: writer) }

  before { create(:studio_membership, studio:, writer:, role: :member) }

  describe "GET /studios/:studio_slug/dashboard/my_draft_pages" do
    context "ログインしていないとき" do
      it "ログイン画面にリダイレクトする" do
        get studio_dashboard_my_draft_pages_path(studio.slug)

        expect(response).to redirect_to(new_account_session_path)
      end
    end

    context "ログインしているとき" do
      before { sign_in writer.account }

      it "自分が担当する下書きのページを表示する" do
        create(:page, zine:, writer:, status: :draft, title: "自分・下書き")

        get studio_dashboard_my_draft_pages_path(studio.slug)

        expect(response.body).to include("自分・下書き")
      end

      it "確認中のページは表示しない" do
        create(:page, zine:, writer:, status: :reviewing, title: "自分・確認中")

        get studio_dashboard_my_draft_pages_path(studio.slug)

        expect(response.body).not_to include("自分・確認中")
      end

      it "確定したページは表示しない" do
        create(:page, zine:, writer:, status: :confirmed, title: "自分・確定")

        get studio_dashboard_my_draft_pages_path(studio.slug)

        expect(response.body).not_to include("自分・確定")
      end

      it "ほかのライターが担当するページは表示しない" do
        other_writer = create(:studio_membership, studio:, role: :member).writer
        create(:page, zine:, writer: other_writer, status: :draft, title: "ほかのライター・下書き")

        get studio_dashboard_my_draft_pages_path(studio.slug)

        expect(response.body).not_to include("ほかのライター・下書き")
      end

      it "ほかのスタジオのページは表示しない" do
        other_studio = create(:studio)
        create(:studio_membership, studio: other_studio, writer:, role: :member)
        other_zine = create(:zine, studio: other_studio, editor: writer)
        create(:page, zine: other_zine, writer:, status: :draft, title: "ほかのスタジオ・下書き")

        get studio_dashboard_my_draft_pages_path(studio.slug)

        expect(response.body).not_to include("ほかのスタジオ・下書き")
      end
    end
  end
end
