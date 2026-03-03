require 'rails_helper'

RSpec.describe LanguageStat, type: :model do
  it 'has a valid factory' do
    expect(build(:language_stat)).to be_valid
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name).scoped_to(:trend_snapshot_id) }
  end

  describe 'scopes' do
    let!(:a) { create(:language_stat, repo_count: 1) }
    let!(:b) { create(:language_stat, repo_count: 5) }

    it 'orders by repo count desc for by_repo_count' do
      expect(LanguageStat.by_repo_count.first).to eq(b)
    end

    it 'limits in top' do
      expect(LanguageStat.top(1)).to eq([b])
    end
  end
end
