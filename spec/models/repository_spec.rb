require 'rails_helper'

RSpec.describe Repository, type: :model do
  it 'has a valid factory' do
    expect(build(:repository)).to be_valid
  end

  describe 'associations' do
    it { should belong_to(:trend_snapshot) }
    it { should have_many(:commit_activities).dependent(:destroy) }
  end

  describe 'validations' do
    it { should validate_presence_of(:github_id) }
    it { should validate_presence_of(:full_name) }
  end

  describe 'scopes' do
    let!(:a) { create(:repository, stars_count: 1) }
    let!(:b) { create(:repository, stars_count: 5) }

    it 'orders by stars desc' do
      expect(Repository.by_stars.first).to eq(b)
    end

    it 'limits in top' do
      expect(Repository.top(1)).to eq([b])
    end

    it 'filters by language' do
      repo = create(:repository, primary_language: 'Ruby')
      expect(Repository.by_language('Ruby')).to include(repo)
    end
  end

  describe 'instance methods' do
    let(:repo) { build(:repository, full_name: 'user/test', url: nil) }

    it 'parses owner and name' do
      expect(repo.owner).to eq('user')
      expect(repo.name).to eq('test')
    end

    it 'falls back to github_url' do
      expect(repo.github_url).to include('github.com/user/test')
    end
  end
end
