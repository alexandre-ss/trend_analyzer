class CommitActivityRetryJob < ApplicationJob
  queue_as :default

  def perform(repository_id)
    repo = Repository.find(repository_id)
    Github::CommitActivityFetcher.new.call(repository: repo)
  rescue Github::StatsNotReadyError
    Rails.logger.warn "[CommitActivityRetryJob] Stats still not ready for repo ##{repository_id}. Giving up."
  rescue => e
    Rails.logger.error "[CommitActivityRetryJob] Error: #{e.message}"
  end
end
