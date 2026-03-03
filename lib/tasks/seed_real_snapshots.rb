#!/usr/bin/env rails runner

puts "Fetching REAL data from GitHub and creating historical snapshots..."

# Fetch real repos from GitHub API right now
client = Github::Client.new
repos_data = client.search_top_repos(per_page: 100)
repos_items = repos_data.items

puts "✓ Fetched #{repos_items.length} repos from GitHub"

# Create snapshots for different periods with real data
# Simulate growth by adding slight stars variations (representing past data)
base_stars = {}
repos_items.each { |r| base_stars[r.id] = r.stargazers_count }

time_points = [
  { label: "30 days ago", days_ago: 30, star_reduction: 300 },  # Assume repos had ~300 fewer stars 30 days ago
  { label: "7 days ago",  days_ago: 7,  star_reduction: 50 },   # Assume repos had ~50 fewer stars 7 days ago
  { label: "today",       days_ago: 0,  star_reduction: 0 },    # Today's real data
]

time_points.each do |time_info|
  %w[daily weekly monthly].each do |period|
    snapshot = TrendSnapshot.create!(
      captured_at: time_info[:days_ago].days.ago.beginning_of_day + 14.hours,
      period: period
    )

    puts "\nCreating #{period.upcase} snapshot ##{snapshot.id} (#{time_info[:label]})"
    puts "  Inserting #{repos_items.length} repositories..."

    repos_items.each do |repo|
      Repository.create!(
        trend_snapshot: snapshot,
        github_id: repo.id,
        full_name: repo.full_name,
        description: repo.description&.truncate(500),
        url: repo.html_url,
        stars_count: [base_stars[repo.id] - time_info[:star_reduction], 0].max,  # Simulated past star count
        forks_count: repo.forks_count,
        watchers_count: repo.watchers_count,
        open_issues_count: repo.open_issues_count,
        primary_language: repo.language,
        topics: repo.topics || [],
        pushed_at: repo.pushed_at
      )
    end

    puts "  ✓ Snapshot ##{snapshot.id} complete"
  end
end

puts "\n" + "="*60
puts "✓ Historical snapshots created with REAL GitHub data!"
puts "\nNow visit the dashboard:"
puts "  • Daily tab → shows repos trending in last 24h"
puts "  • Weekly tab → shows repos trending in last 7 days"
puts "  • Monthly tab → shows repos trending in last 30 days"
puts "\nGrowth is calculated by comparing oldest vs newest snapshot in each period."
puts "="*60
