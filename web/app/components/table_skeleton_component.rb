# frozen_string_literal: true

class TableSkeletonComponent < ApplicationComponent
  def initialize(columns: 2, rows: 3)
    @columns = columns
    @rows = rows
  end
end
