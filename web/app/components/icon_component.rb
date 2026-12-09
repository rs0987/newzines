# frozen_string_literal: true

class IconComponent < ApplicationComponent
  SIZES = {
    xs: "size-3",
    md: "size-4",
    lg: "size-5"
  }.freeze

  def initialize(size: :md)
    @size = size
  end

  private

  def size_class
    SIZES.fetch(@size)
  end
end
