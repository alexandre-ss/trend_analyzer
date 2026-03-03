class SnapshotFetchJob < ApplicationJob
  queue_as :default

  def perform(period: "weekly")
    Rails.logger.info "[SnapshotFetchJob] Starting snapshot for period=#{period}..."

    snapshot = TrendSnapshot.create!(
      captured_at: Time.current,
      period: period
    )

    Github::TrendingReposFetcher.new.call(snapshot: snapshot)

    AggregateStatsJob.perform_later(snapshot.id)

    Rails.logger.info "[SnapshotFetchJob] Snapshot ##{snapshot.id} complete."
  rescue Github::RateLimitError => e
    wait_seconds = [e.reset_at - Time.current, 0].max.ceil + 10
    Rails.logger.warn "[SnapshotFetchJob] Rate limit hit. Retrying in #{wait_seconds}s."
    retry_job wait: wait_seconds.seconds
  rescue ActiveRecord::RecordNotUnique
    Rails.logger.warn "[SnapshotFetchJob] Snapshot for #{period} today already exists. Skipping."
  end
end
