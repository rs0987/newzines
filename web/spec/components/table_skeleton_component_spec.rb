# frozen_string_literal: true

require "rails_helper"

RSpec.describe TableSkeletonComponent, type: :component do
  context "列数と行数を指定しないとき" do
    it "2 列のスケルトンを表示する" do
      html = render_inline(described_class.new)

      expect(html.css("th .skeleton").size).to eq 2
    end

    it "3 行のスケルトンを表示する" do
      html = render_inline(described_class.new)

      expect(html.css("tbody tr").size).to eq 3
    end
  end

  context "列数と行数を指定したとき" do
    it "指定した列数のスケルトンを表示する" do
      html = render_inline(described_class.new(columns: 4, rows: 5))

      expect(html.css("th .skeleton").size).to eq 4
    end

    it "指定した行数のスケルトンを表示する" do
      html = render_inline(described_class.new(columns: 4, rows: 5))

      expect(html.css("tbody tr").size).to eq 5
    end
  end
end
