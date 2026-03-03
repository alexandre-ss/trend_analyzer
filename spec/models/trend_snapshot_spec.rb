require 'rails_helper'

RSpec.describe TrendSnapshot, type: :model do
  it 'has valid factory' do
    expect(build(:trend_snapshot)).to be_valid
  end

  describe 'validations' do
    it { should validate_presence_of(:captured_at) }
    it { should validate_inclusion_of(:period).in_array(TrendSnapshot::PERIODS) }

    context 'uniqueness per day' do
      let!(:first) { create(:trend_snapshot, period: 'weekly', captured_at: Time.current) }

      it 'does not allow a second snapshot for same period today' do
        dup = build(:trend_snapshot, period: 'weekly', captured_at: Time.current)
        expect(dup).not_to be_valid
        expect(dup.errors[:period]).to include('already exists for today')
      end
    end
  end

  describe 'scopes' do
    before do
      create(:trend_snapshot, period: 'daily', captured_at: 2.days.ago)
      create(:trend_snapshot, period: 'weekly', captured_at: 1.day.ago)
      create(:trend_snapshot, period: 'monthly', captured_at: Time.current)
    end

    it 'returns most recent first' do
      expect(TrendSnapshot.recent.map(&:period)).to eq(%w[monthly weekly daily])
    end

    it 'latest_for returns correct period' do
      expect(TrendSnapshot.latest_for('weekly').period).to eq('weekly')
    end
  end

  describe '#total_stars' do
    it 'sums stars of associated repositories' do
      snapshot = create(:trend_snapshot)
      create(:repository, trend_snapshot: snapshot, stars_count: 5)
      create(:repository, trend_snapshot: snapshot, stars_count: 3)
      expect(snapshot.total_stars).to eq(8)
    end
  end
end
