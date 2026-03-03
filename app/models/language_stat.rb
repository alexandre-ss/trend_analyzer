class LanguageStat < ApplicationRecord
  belongs_to :trend_snapshot

  validates :name, presence: true
  validates :name, uniqueness: { scope: :trend_snapshot_id }

  scope :by_repo_count, -> { order(repo_count: :desc) }
  scope :top,           ->(n = 10) { by_repo_count.limit(n) }
end
