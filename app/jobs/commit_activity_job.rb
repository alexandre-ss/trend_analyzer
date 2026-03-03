class CommitActivityJob < ApplicationJob
  queue_as :default

  RETRY_DELAY = 60.seconds
  TOP_REPOS_COUNT = 10

  def perform
    snapshot = TrendSnapshot.latest
    unless snapshot
      Rails.logger.warn "[CommitActivityJob] No snapshots found. Skipping."
      return
    end

    top_repos = snapshot.repositories.top(TOP_REPOS_COUNT)

    top_repos.each do |repo|
      fetch_for_repo(repo)
      sleep 0.5  # gentle rate-limit courtesy
    end
  end

  private

  def fetch_for_repo(repo)
    Github::CommitActivityFetcher.new.call(repository: repo)
  rescue Github::StatsNotReadyError
    CommitActivityRetryJob.set(wait: RETRY_DELAY).perform_later(repo.id)
  rescue Github::RateLimitError => e
    wait_seconds = [e.reset_at - Time.current, 0].max.ceil + 10
    retry_job wait: wait_seconds.seconds
  rescue => e
    Rails.logger.error "[CommitActivityJob] Error fetching #{repo.full_name}: #{e.message}"
  end
end
