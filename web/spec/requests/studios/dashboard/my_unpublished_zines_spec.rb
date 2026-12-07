# frozen_string_literal: true

require "rails_helper"

RSpec.describe "スタジオサイトのダッシュボードの自分が責任編集者の未発行の ZINE", type: :request do
  let(:studio) { create(:studio) }
  let(:editor) { create(:writer) }

  before { create(:studio_membership, studio:, writer: editor, role: :member) }

  describe "GET /studios/:studio_slug/dashboard/my_unpublished_zines" do
    context "ログインしていないとき" do
      it "ログイン画面にリダイレクトする" do
        get studio_dashboard_my_unpublished_zines_path(studio.slug)

        expect(response).to redirect_to(new_account_session_path)
      end
    end

    context "ログインしているとき" do
      before { sign_in editor.account }

      it "自分が責任編集者の、未発行の ZINE を表示する" do
        create(:zine, studio:, editor:, title: "自分の ZINE・未発行", published_at: nil)

        get studio_dashboard_my_unpublished_zines_path(studio.slug)

        expect(response.body).to include("自分の ZINE・未発行")
      end

      it "発行した ZINE は表示しない" do
        create(:zine, studio:, editor:, title: "自分の ZINE・発行済み", published_at: Time.current)

        get studio_dashboard_my_unpublished_zines_path(studio.slug)

        expect(response.body).not_to include("自分の ZINE・発行済み")
      end

      it "ほかの責任編集者の ZINE は表示しない" do
        other_editor = create(:studio_membership, studio:, role: :member).writer
        create(:zine, studio:, editor: other_editor, title: "ほかの責任編集者の ZINE・未発行", published_at: nil)

        get studio_dashboard_my_unpublished_zines_path(studio.slug)

        expect(response.body).not_to include("ほかの責任編集者の ZINE・未発行")
      end

      it "ほかのスタジオの ZINE は表示しない" do
        other_studio = create(:studio)
        create(:studio_membership, studio: other_studio, writer: editor, role: :member)
        create(:zine, studio: other_studio, editor:, title: "ほかのスタジオ・未発行", published_at: nil)

        get studio_dashboard_my_unpublished_zines_path(studio.slug)

        expect(response.body).not_to include("ほかのスタジオ・未発行")
      end
    end
  end
end
