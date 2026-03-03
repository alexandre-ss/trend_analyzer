require 'rails_helper'

RSpec.describe CommitActivity, type: :model do
  it 'has a valid factory' do
    expect(build(:commit_activity)).to be_valid
  end

  describe 'validations' do
    it { should validate_presence_of(:week_timestamp) }
    it { should validate_uniqueness_of(:week_timestamp).scoped_to(:repository_id) }
  end

  describe 'scopes' do
    let!(:activity) { create(:commit_activity, week_timestamp: 1.week.ago.beginning_of_week.to_i) }
    it 'current_week returns only current' do
      expect(CommitActivity.current_week).to_not include(activity)
    end
  end

  describe '#week_date' do
    it 'converts timestamp to date' do
      activity = build(:commit_activity, week_timestamp: Time.current.beginning_of_week.to_i)
      expect(activity.week_date).to eq(Time.current.beginning_of_week.to_date)
    end
  end
end
