class TrendSnapshot < ApplicationRecord
  PERIODS = %w[daily weekly monthly].freeze

  has_many :repositories,   dependent: :destroy
  has_many :language_stats,  dependent: :destroy
  has_many :topic_trends,    dependent: :destroy

  validates :captured_at, presence: true
  validates :period, inclusion: { in: PERIODS }
  # ensure only one snapshot per period per day
  # `scope` must be a symbol or array; use `conditions` for dynamic queries
  validates :period, uniqueness: {
    conditions: -> { where("captured_at::date = CURRENT_DATE") },
    message: "already exists for today"
  }

  scope :recent,   -> { order(captured_at: :desc) }
  scope :daily,    -> { where(period: "daily") }
  scope :weekly,   -> { where(period: "weekly") }
  scope :monthly,  -> { where(period: "monthly") }

  def self.latest
    recent.first
  end

  def self.latest_for(period)
    where(period: period).recent.first
  end

  def self.previous_for(snapshot)
    where(period: snapshot.period)
      .where("captured_at < ?", snapshot.captured_at)
      .recent.first
  end

  def total_stars
    repositories.sum(:stars_count)
  end

  def total_forks
    repositories.sum(:forks_count)
  end
end
