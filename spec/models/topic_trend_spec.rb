require 'rails_helper'

RSpec.describe TopicTrend, type: :model do
  it 'has a valid factory' do
    expect(build(:topic_trend)).to be_valid
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name).scoped_to(:trend_snapshot_id) }
  end

  describe 'scopes' do
    before do
      create(:topic_trend, repo_count: 1)
      create(:topic_trend, repo_count: TopicTrend::MIN_REPOS)
    end

    it 'returns significant only' do
      expect(TopicTrend.significant.pluck(:repo_count).min).to be >= TopicTrend::MIN_REPOS
    end

    it 'limits in top' do
      expect(TopicTrend.top(1).size).to eq(1)
    end
  end
end
