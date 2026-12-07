# frozen_string_literal: true

class ZineCardComponent < ApplicationComponent
  def initialize(zine:)
    @zine = zine
  end
end
