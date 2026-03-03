class AggregateStatsJob < ApplicationJob
  queue_as :default

  def perform(snapshot_id)
    snapshot = TrendSnapshot.find(snapshot_id)

    Stats::LanguageAggregator.new.call(snapshot: snapshot)
    Stats::TopicAggregator.new.call(snapshot: snapshot)

    Rails.logger.info "[AggregateStatsJob] Aggregation complete for snapshot ##{snapshot_id}."
  end
end
