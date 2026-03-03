require 'rails_helper'

RSpec.describe Stats::TopicAggregator, type: :service do
  describe '#call' do
    it 'creates topic trends from repos topics' do
      snapshot = create(:trend_snapshot)
      repo = create(:repository, trend_snapshot: snapshot, topics: ['rails', 'ruby'])
      repo2 = create(:repository, trend_snapshot: snapshot, topics: ['rails'])

      expect {
        described_class.new.call(snapshot: snapshot)
      }.to change { TopicTrend.count }.by(1)

      trend = TopicTrend.last
      expect(trend.name).to eq('rails')
      expect(trend.repo_count).to eq(2)
    end

    it 'skips topics with less than MIN_REPOS' do
      snapshot = create(:trend_snapshot)
      create(:repository, trend_snapshot: snapshot, topics: ['silly'])

      expect {
        described_class.new.call(snapshot: snapshot)
      }.not_to change { TopicTrend.count }
    end
  end
end
