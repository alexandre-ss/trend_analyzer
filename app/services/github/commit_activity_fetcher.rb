module Github
  class CommitActivityFetcher
    def initialize(client: Github::Client.new)
      @client = client
    end

    def call(repository:)
      Rails.logger.info "[CommitActivityFetcher] Fetching commits for #{repository.full_name}..."

      weekly_data = @client.commit_activity(repository.full_name)
      return 0 if weekly_data.blank?

      records = weekly_data.map do |week|
        {
          repository_id:  repository.id,
          week_timestamp: week[:week],
          commit_count:   week[:total],
          additions:      0,
          deletions:      0,
          fetched_at:     Time.current,
          created_at:     Time.current,
          updated_at:     Time.current
        }
      end

      CommitActivity.upsert_all(
        records,
        unique_by: [:repository_id, :week_timestamp]
      )

      # Broadcast current week count to ActionCable after update
      current_week_count = records
        .find { |r| r[:week_timestamp] == Time.current.beginning_of_week.to_i }
        &.dig(:commit_count) || 0

      ActionCable.server.broadcast(
        "commit_counter",
        {
          repository: repository.full_name,
          count: current_week_count,
          updated_at: Time.current.iso8601
        }
      )

      Rails.logger.info "[CommitActivityFetcher] Upserted #{records.size} weeks for #{repository.full_name}."
      records.size
    rescue Github::StatsNotReadyError
      Rails.logger.warn "[CommitActivityFetcher] Stats not ready for #{repository.full_name}. Will retry."
      raise  # Let the job handle retry
    end
  end
end
