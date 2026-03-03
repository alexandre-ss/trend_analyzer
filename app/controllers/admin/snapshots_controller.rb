module Admin
  class SnapshotsController < ApplicationController
    def create
      period = params[:period].presence_in(TrendSnapshot::PERIODS) || "weekly"
      SnapshotFetchJob.perform_later(period: period)
      redirect_to root_path, notice: "Snapshot job enqueued for period: #{period}"
    end
  end
end
