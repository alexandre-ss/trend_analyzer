module Stats
  class LanguageAggregator
    def call(snapshot:)
      repos = snapshot.repositories.where.not(primary_language: nil)
      total = repos.count.to_f
      return if total.zero?

      grouped = repos.group(:primary_language)
                     .select("primary_language, COUNT(*) as repo_count, SUM(stars_count) as total_stars")

      records = grouped.map do |row|
        {
          trend_snapshot_id: snapshot.id,
          name:        row.primary_language,
          repo_count:  row.repo_count,
          total_stars: row.total_stars,
          avg_stars:   (row.total_stars.to_f / row.repo_count).round,
          percentage:  ((row.repo_count / total) * 100).round(2),
          created_at:  Time.current,
          updated_at:  Time.current
        }
      end

      LanguageStat.insert_all(records)
      Rails.logger.info "[LanguageAggregator] Created #{records.size} language stats for snapshot ##{snapshot.id}."
    end
  end
end
