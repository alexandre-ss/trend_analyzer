require 'rails_helper'

RSpec.describe Stats::LanguageAggregator, type: :service do
  describe '#call' do
    it 'creates language stats for snapshot' do
      snapshot = create(:trend_snapshot)
      create(:repository, trend_snapshot: snapshot, primary_language: 'Ruby', stars_count: 10)
      create(:repository, trend_snapshot: snapshot, primary_language: 'Ruby', stars_count: 20)

      expect {
        described_class.new.call(snapshot: snapshot)
      }.to change { LanguageStat.count }.by(1)

      stat = LanguageStat.last
      expect(stat.repo_count).to eq(2)
      expect(stat.total_stars).to eq(30)
    end

    it 'does nothing for empty repos' do
      snapshot = create(:trend_snapshot)
      expect {
        described_class.new.call(snapshot: snapshot)
      }.not_to change { LanguageStat.count }
    end
  end
end
