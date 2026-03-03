class ApplicationController < ActionController::Base
  before_action :set_current_snapshot

  private

  def set_current_snapshot
    @current_snapshot = TrendSnapshot.latest
  end

  def selected_period
    params[:period].presence_in(TrendSnapshot::PERIODS) || "weekly"
  end
  helper_method :selected_period
end
