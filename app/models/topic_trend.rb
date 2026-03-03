class TopicTrend < ApplicationRecord
  belongs_to :trend_snapshot

  MIN_REPOS = 3

  validates :name, presence: true
  validates :name, uniqueness: { scope: :trend_snapshot_id }

  scope :by_repo_count, -> { order(repo_count: :desc) }
  scope :significant,   -> { where("repo_count >= ?", MIN_REPOS) }
  scope :top,           ->(n = 20) { significant.by_repo_count.limit(n) }
end
