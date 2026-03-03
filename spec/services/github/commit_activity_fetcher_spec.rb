require 'rails_helper'

RSpec.describe Github::CommitActivityFetcher, type: :service do
  let(:repository) { create(:repository) }
  let(:client) { double('client') }
  let(:fetcher) { described_class.new(client: client) }

  it 'upserts weekly data and broadcasts' do
    weekly = [{ week: Time.current.beginning_of_week.to_i, total: 3 }]
    allow(client).to receive(:commit_activity).and_return(weekly)

    expect(ActionCable.server).to receive(:broadcast).with("commit_counter", hash_including(:repository, :count))
    expect {
      fetcher.call(repository: repository)
    }.to change { CommitActivity.count }.by(1)
  end

  it 'raises when stats not ready' do
    allow(client).to receive(:commit_activity).and_raise(Github::StatsNotReadyError)
    expect { fetcher.call(repository: repository) }.to raise_error(Github::StatsNotReadyError)
  end
end
