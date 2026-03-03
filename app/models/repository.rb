class Repository < ApplicationRecord
  belongs_to :trend_snapshot
  has_many :commit_activities, dependent: :destroy

  validates :github_id, presence: true
  validates :full_name, presence: true

  scope :by_stars,    -> { order(stars_count: :desc) }
  scope :top,         ->(n = 10) { by_stars.limit(n) }
  scope :by_language, ->(lang) { where(primary_language: lang) }

  def owner
    full_name.split("/").first
  end

  def name
    full_name.split("/").last
  end

  def github_url
    url.presence || "https://github.com/#{full_name}"
  end

  def current_week_commits
    now = Time.current.beginning_of_week.to_i
    commit_activities.find_by(week_timestamp: now)&.commit_count || 0
  end

  def weekly_commits_sparkline
    commit_activities
      .order(week_timestamp: :desc)
      .limit(7)
      .pluck(:commit_count)
      .reverse
  end

  def language_color
    LANGUAGE_COLORS[primary_language] || "#8B949E"
  end

  LANGUAGE_COLORS = {
    "JavaScript" => "#F0DB4F",
    "TypeScript" => "#3178C6",
    "Python"     => "#3572A5",
    "Ruby"       => "#CC342D",
    "Go"         => "#00ADD8",
    "Rust"       => "#DEA584",
    "Java"       => "#B07219",
    "C"          => "#555555",
    "C++"        => "#F34B7D",
    "C#"         => "#178600",
    "PHP"        => "#4F5D95",
    "Swift"      => "#F05138",
    "Kotlin"     => "#A97BFF",
    "Scala"      => "#DC322F",
    "Elixir"     => "#6E4A7E",
    "Haskell"    => "#5E5086",
    "Shell"      => "#89E051",
    "Dockerfile" => "#384D54"
  }.freeze
end
