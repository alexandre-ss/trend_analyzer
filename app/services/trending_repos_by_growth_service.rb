class TrendingReposByGrowthService
  def initialize(period: "weekly")
    @period = period
  end

  def call
    latest_snapshot = TrendSnapshot.latest_for(@period)
    return [] if latest_snapshot.nil?

    # Find the oldest snapshot of the same period type (for comparison)
    # This gives us the longest historical span available
    oldest_snapshot = TrendSnapshot
      .where(period: @period)
      .order(captured_at: :asc)
      .first

    # If no older snapshot exists or only one snapshot, fallback to star count
    if oldest_snapshot.nil? || oldest_snapshot.id == latest_snapshot.id
      Rails.logger.info "[TrendingReposByGrowthService] No historical data found for #{@period}. Using star ranking."
      return latest_snapshot.repositories.top(10)
    end

    Rails.logger.info "[TrendingReposByGrowthService] Calculating growth for '#{@period}' (comparing snapshot ##{oldest_snapshot.id} vs ##{latest_snapshot.id})"

    # Calculate growth by comparing snapshots
    growth_by_repo = calculate_growth(oldest_snapshot, latest_snapshot)

    # Get repos from latest snapshot and sort by growth
    repos_with_growth = latest_snapshot.repositories
      .map { |repo| [repo, growth_by_repo[repo.github_id] || 0] }
      .sort_by { |repo, growth| -growth }

    repos_with_growth.each_with_index do |(repo, growth), idx|
      Rails.logger.debug "[TrendingReposByGrowthService] #{idx+1}. #{repo.full_name} - Growth: +#{growth} ⭐"
    end

    repos_with_growth.map(&:first).take(10)
  end

  private

  def calculate_growth(old_snapshot, new_snapshot)
    # Build a map of github_id => stars for old snapshot
    old_stars = Repository
      .where(trend_snapshot_id: old_snapshot.id)
      .pluck(:github_id, :stars_count)
      .to_h

    # Calculate growth for new snapshot repos
    growth = {}
    Repository.where(trend_snapshot_id: new_snapshot.id).each do |repo|
      old_count = old_stars[repo.github_id] || repo.stars_count
      growth[repo.github_id] = repo.stars_count - old_count
    end

    growth
  end
end
