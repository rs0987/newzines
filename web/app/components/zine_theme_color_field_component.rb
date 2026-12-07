# frozen_string_literal: true

class ZineThemeColorFieldComponent < ApplicationComponent
  def initialize(form, hint: nil)
    @form = form
    @hint = hint
  end
end
