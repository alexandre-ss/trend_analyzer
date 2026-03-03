module Stats
  class TopicAggregator
    def call(snapshot:)
      topic_counts = Hash.new { |h, k| h[k] = { count: 0, stars: 0 } }

      snapshot.repositories.each do |repo|
        repo.topics.each do |topic|
          normalized = topic.downcase.strip.gsub(/\s+/, "-")
          topic_counts[normalized][:count]  += 1
          topic_counts[normalized][:stars]  += repo.stars_count
        end
      end

      records = topic_counts
        .select { |_, v| v[:count] >= TopicTrend::MIN_REPOS }
        .map do |name, data|
          {
            trend_snapshot_id: snapshot.id,
            name:        name,
            repo_count:  data[:count],
            total_stars: data[:stars],
            created_at:  Time.current,
            updated_at:  Time.current
          }
        end

      TopicTrend.insert_all(records) if records.any?
      Rails.logger.info "[TopicAggregator] Created #{records.size} topic trends for snapshot ##{snapshot.id}."
    end
  end
end
