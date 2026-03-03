require 'rails_helper'

RSpec.describe RepositoriesController, type: :controller do
  describe 'GET #index' do
    let!(:snapshot) { create(:trend_snapshot, period: 'weekly') }
    before do
      allow(TrendSnapshot).to receive(:latest_for).and_return(snapshot)
    end

    it 'returns http success' do
      get :index
      expect(response).to have_http_status(:success)
    end

    it 'applies language filter' do
      repo = create(:repository, trend_snapshot: snapshot, primary_language: 'Ruby')
      get :index, params: { language: 'Ruby' }
      expect(assigns(:repositories)).to include(repo)
    end

    it 'applies topic filter' do
      repo = create(:repository, trend_snapshot: snapshot, topics: ['rails'])
      get :index, params: { topic: 'rails' }
      expect(assigns(:repositories)).to include(repo)
    end
  end

  describe 'GET #show' do
    let(:repo) { create(:repository) }
    it 'assigns repository and commit_history' do
      get :show, params: { id: repo.id }
      expect(assigns(:repository)).to eq(repo)
      expect(assigns(:commit_history)).to_not be_nil
    end
  end
end
