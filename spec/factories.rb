# spec/factories.rb

FactoryBot.define do
  factory :trend_snapshot do
    captured_at { Time.current }
    period { TrendSnapshot::PERIODS.sample }

    # After create hook to create associations if needed
  end

  factory :repository do
    trend_snapshot
    github_id { rand(1_000_000) }
    full_name { "owner/repo#{rand(1000)}" }
    description { "Test repository" }
    url { "https://github.com/owner/repo" }
    homepage { "" }
    stars_count { rand(1000) }
    forks_count { rand(1000) }
    watchers_count { rand(1000) }
    open_issues_count { rand(1000) }
    primary_language { "Ruby" }
    topics { [] }
    pushed_at { Time.current }
  end

  factory :language_stat do
    trend_snapshot
    name { "Ruby" }
    repo_count { 1 }
    total_stars { 10 }
    avg_stars { 10 }
    percentage { 100.0 }
  end

  factory :topic_trend do
    trend_snapshot
    name { "rails" }
    repo_count { TopicTrend::MIN_REPOS }
    total_stars { 0 }
  end

  factory :commit_activity do
    repository
    week_timestamp { Time.current.beginning_of_week.to_i }
    commit_count { 5 }
    additions { 0 }
    deletions { 0 }
    fetched_at { Time.current }
  end
end
