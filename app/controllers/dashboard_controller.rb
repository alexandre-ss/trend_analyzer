class DashboardController < ApplicationController
  def index
    @snapshot = TrendSnapshot.latest_for(selected_period)
    return if @snapshot.nil?

    @previous_snapshot = TrendSnapshot.previous_for(@snapshot)
    # Show trending repos by star growth during the selected period
    @top_repos      = TrendingReposByGrowthService.new(period: selected_period).call
    @language_stats = @snapshot.language_stats.top(8)
    @topic_trends   = @snapshot.topic_trends.top(20)
    @total_stars    = @snapshot.total_stars
    @total_commits  = CommitActivity.current_week.sum(:commit_count)
  end
end
