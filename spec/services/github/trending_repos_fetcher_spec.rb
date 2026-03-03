require 'rails_helper'

RSpec.describe Github::TrendingReposFetcher, type: :service do
  let(:snapshot) { create(:trend_snapshot) }
  let(:client) { double('client') }
  let(:fetcher) { described_class.new(client: client) }

  it 'inserts repos returned by client' do
    repo_double = OpenStruct.new(
      id: 1,
      full_name: 'user/repo',
      description: 'hello',
      html_url: 'https://github.com/user/repo',
      homepage: '',
      stargazers_count: 5,
      forks_count: 1,
      watchers_count: 2,
      open_issues_count: 0,
      language: 'Ruby',
      topics: [],
      pushed_at: Time.current
    )
    result = OpenStruct.new(items: [repo_double])
    allow(client).to receive(:search_top_repos).and_return(result)

    expect {
      fetcher.call(snapshot: snapshot)
    }.to change { Repository.count }.by(1)
  end
end
