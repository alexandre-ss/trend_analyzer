module Github
  class TrendingReposFetcher
    FETCH_COUNT = 100

    def initialize(client: Github::Client.new)
      @client = client
    end

    def call(snapshot:)
      Rails.logger.info "[TrendingReposFetcher] Fetching top #{FETCH_COUNT} repos..."

      result = @client.search_top_repos(per_page: FETCH_COUNT)
      repos_data = result.items

      repos_to_insert = repos_data.map do |repo|
        {
          trend_snapshot_id: snapshot.id,
          github_id:         repo.id,
          full_name:         repo.full_name,
          description:       repo.description&.truncate(500),
          url:               repo.html_url,
          homepage:          repo.homepage,
          stars_count:       repo.stargazers_count,
          forks_count:       repo.forks_count,
          watchers_count:    repo.watchers_count,
          open_issues_count: repo.open_issues_count,
          primary_language:  repo.language,
          topics:            repo.topics || [],
          pushed_at:         repo.pushed_at,
          created_at:        Time.current,
          updated_at:        Time.current
        }
      end

      Repository.insert_all(repos_to_insert)

      Rails.logger.info "[TrendingReposFetcher] Inserted #{repos_to_insert.size} repositories."
      repos_to_insert.size
    end
  end
end
