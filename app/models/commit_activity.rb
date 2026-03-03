class CommitActivity < ApplicationRecord
  belongs_to :repository

  validates :week_timestamp, presence: true
  validates :week_timestamp, uniqueness: { scope: :repository_id }

  scope :current_week, -> {
    where(week_timestamp: Time.current.beginning_of_week.to_i)
  }

  scope :recent_weeks, ->(n = 7) {
    order(week_timestamp: :desc).limit(n)
  }

  def week_date
    Time.at(week_timestamp).to_date
  end
end
