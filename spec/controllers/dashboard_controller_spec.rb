require 'rails_helper'

RSpec.describe DashboardController, type: :controller do
  describe 'GET #index' do
    context 'when snapshot exists' do
      let!(:snapshot) { create(:trend_snapshot, period: 'weekly') }

      before do
        allow(TrendSnapshot).to receive(:latest_for).and_return(snapshot)
      end

      it 'assigns instance variables' do
        get :index
        expect(assigns(:snapshot)).to eq(snapshot)
        expect(assigns(:top_repos)).to_not be_nil
      end
    end

    context 'when no snapshot' do
      before { allow(TrendSnapshot).to receive(:latest_for).and_return(nil) }
      it 'renders index without error' do
        expect { get :index }.not_to raise_error
      end
    end
  end
end
