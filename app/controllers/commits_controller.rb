class CommitsController < ApplicationController
  def index
    @snapshot = TrendSnapshot.latest
    return if @snapshot.nil?

    @top_repos = @snapshot.repositories.top(10)
    @current_week = Time.current.beginning_of_week.to_i

    @commit_data = @top_repos.map do |repo|
      {
        repo: repo,
        weekly_commits: repo.commit_activities
                            .order(week_timestamp: :desc)
                            .limit(12)
                            .pluck(:week_timestamp, :commit_count)
      }
    end

    @total_this_week = CommitActivity.current_week.sum(:commit_count)
  end
end
