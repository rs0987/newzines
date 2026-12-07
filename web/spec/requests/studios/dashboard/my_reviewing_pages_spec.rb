# frozen_string_literal: true

require "rails_helper"

RSpec.describe "スタジオサイトのダッシュボードの未確認のページ", type: :request do
  let(:studio) { create(:studio) }
  let(:editor) { create(:writer) }
  let(:writer) { create(:studio_membership, studio:, role: :member).writer }
  let(:zine) { create(:zine, studio:, editor:) }

  before { create(:studio_membership, studio:, writer: editor, role: :member) }

  describe "GET /studios/:studio_slug/dashboard/my_reviewing_pages" do
    context "ログインしていないとき" do
      it "ログイン画面にリダイレクトする" do
        get studio_dashboard_my_reviewing_pages_path(studio.slug)

        expect(response).to redirect_to(new_account_session_path)
      end
    end

    context "ログインしているとき" do
      before { sign_in editor.account }

      it "自分が責任編集者の ZINE の、確認中のページを表示する" do
        create(:page, zine:, writer:, status: :reviewing, title: "自分の ZINE・確認中")

        get studio_dashboard_my_reviewing_pages_path(studio.slug)

        expect(response.body).to include("自分の ZINE・確認中")
      end

      it "下書きのページは表示しない" do
        create(:page, zine:, writer:, status: :draft, title: "自分の ZINE・下書き")

        get studio_dashboard_my_reviewing_pages_path(studio.slug)

        expect(response.body).not_to include("自分の ZINE・下書き")
      end

      it "確定したページは表示しない" do
        create(:page, zine:, writer:, status: :confirmed, title: "自分の ZINE・確定")

        get studio_dashboard_my_reviewing_pages_path(studio.slug)

        expect(response.body).not_to include("自分の ZINE・確定")
      end

      it "ほかの責任編集者の ZINE のページは表示しない" do
        other_zine = create(:zine, studio:, editor: writer)
        create(:page, zine: other_zine, writer: editor, status: :reviewing, title: "ほかの責任編集者の ZINE・確認中")

        get studio_dashboard_my_reviewing_pages_path(studio.slug)

        expect(response.body).not_to include("ほかの責任編集者の ZINE・確認中")
      end

      it "ほかのスタジオのページは表示しない" do
        other_studio = create(:studio)
        create(:studio_membership, studio: other_studio, writer: editor, role: :member)
        other_zine = create(:zine, studio: other_studio, editor:)
        create(:page, zine: other_zine, writer: editor, status: :reviewing, title: "ほかのスタジオ・確認中")

        get studio_dashboard_my_reviewing_pages_path(studio.slug)

        expect(response.body).not_to include("ほかのスタジオ・確認中")
      end
    end
  end
end
