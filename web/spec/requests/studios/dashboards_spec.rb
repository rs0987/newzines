# frozen_string_literal: true

require "rails_helper"

RSpec.describe "スタジオサイトのトップ", type: :request do
  let(:studio) { create(:studio, name: "映画好きの集まり", slug: "cinema01") }
  let(:writer) { create(:writer, account: create(:account, username: "writer01")) }

  describe "GET /studios/:studio_slug" do
    context "ログインしていないとき" do
      it "ログイン画面にリダイレクトする" do
        get studio_root_path(studio.slug)

        expect(response).to redirect_to(new_account_session_path)
      end
    end

    context "ログインしているとき" do
      before { sign_in writer.account }

      context "スタジオに所属しているとき" do
        before { create(:studio_membership, studio:, writer:, role: :owner) }

        it "メニューにスタジオ名を表示する" do
          get studio_root_path(studio.slug)

          html = Nokogiri::HTML(response.body)
          expect(html.at_css("nav[aria-label='スタジオメニュー'] a[href='#{studio_root_path(studio.slug)}']").text).to eq "映画好きの集まり"
        end

        it "自分が担当の未完了のページを読み込む" do
          get studio_root_path(studio.slug)

          html = Nokogiri::HTML(response.body)
          expect(html.at_css("turbo-frame#my_draft_pages")["src"]).to eq studio_dashboard_my_draft_pages_path(studio.slug)
        end

        it "自分が責任編集者の未確認のページを読み込む" do
          get studio_root_path(studio.slug)

          html = Nokogiri::HTML(response.body)
          expect(html.at_css("turbo-frame#my_reviewing_pages")["src"]).to eq studio_dashboard_my_reviewing_pages_path(studio.slug)
        end

        it "自分が責任編集者の未発行の ZINE を読み込む" do
          get studio_root_path(studio.slug)

          html = Nokogiri::HTML(response.body)
          expect(html.at_css("turbo-frame#my_unpublished_zines")["src"]).to eq studio_dashboard_my_unpublished_zines_path(studio.slug)
        end
      end

      context "スタジオに所属していないとき" do
        before { create(:studio_membership, studio: create(:studio, name: "本の虫", slug: "books01"), writer:, role: :owner) }

        it "404 を返す" do
          get studio_root_path(studio.slug)

          expect(response).to have_http_status(:not_found)
        end
      end

      context "スタジオが存在しないとき" do
        it "404 を返す" do
          get studio_root_path("nothing01")

          expect(response).to have_http_status(:not_found)
        end
      end
    end

    context "ライターではないアカウントでログインしているとき" do
      before { sign_in create(:account, username: "reader01") }

      it "404 を返す" do
        get studio_root_path(studio.slug)

        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
