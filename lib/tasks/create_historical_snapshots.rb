#!/usr/bin/env rails runner

puts "Creating historical snapshots from current data..."

# Get the most recent snapshot (daily, weekly, monthly - use any one)
original_daily = TrendSnapshot.where(period: "daily").recent.first
original_weekly = TrendSnapshot.where(period: "weekly").recent.first
original_monthly = TrendSnapshot.where(period: "monthly").recent.first

unless original_daily && original_weekly && original_monthly
  puts "ERROR: No snapshots found. Run 'rails db:seed' first."
  exit 1
end

# Create snapshots for 7 days ago and 30 days ago by duplicating current repos with slight star variance
[7, 30].each do |days_ago|
  daily_snap = TrendSnapshot.create!(
    captured_at: days_ago.days.ago.beginning_of_day + 14.hours,
    period: "daily"
  )

  weekly_snap = TrendSnapshot.create!(
    captured_at: days_ago.days.ago.beginning_of_day + 14.hours,
    period: "weekly"
  )

  monthly_snap = TrendSnapshot.create!(
    captured_at: days_ago.days.ago.beginning_of_day + 14.hours,
    period: "monthly"
  )

  [
    [original_daily, daily_snap],
    [original_weekly, weekly_snap],
    [original_monthly, monthly_snap]
  ].each do |original, new_snap|
    original.repositories.each_with_index do |repo, idx|
      # Simulate star growth: older snapshots have fewer stars
      star_reduction = days_ago == 30 ? 300 : 50

      Repository.create!(
        trend_snapshot: new_snap,
        github_id: repo.github_id,
        full_name: repo.full_name,
        description: repo.description,
        url: repo.url,
        stars_count: [repo.stars_count - star_reduction, 0].max,
        forks_count: repo.forks_count,
        watchers_count: repo.watchers_count,
        open_issues_count: repo.open_issues_count,
        primary_language: repo.primary_language,
        topics: repo.topics,
        pushed_at: repo.pushed_at
      )
    end

    puts "✓ Created snapshot ##{new_snap.id} (#{new_snap.period} - #{days_ago} days ago)"
  end
end

puts "\n" + "="*60
puts "✓ Historical snapshots created!"
puts "\nDataBase now contains:"
puts "  • Snapshots from 30 days ago"
puts "  • Snapshots from 7 days ago"
puts "  • Snapshots from today"
puts "\nNow test on dashboard:"
puts "  • Daily tab → shows growth in last 24h"
puts "  • Weekly tab → shows growth in last 7 days"
puts "  • Monthly tab → shows growth in last 30 days"
puts "="*60
