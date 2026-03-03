module Github
  class Client
    RATE_LIMIT_BUFFER = 100  # Keep 100 requests in reserve

    def initialize
      @client = Octokit::Client.new(
        access_token: ENV.fetch("GITHUB_ACCESS_TOKEN"),
        auto_paginate: false
      )
    end

    def search_top_repos(per_page: 100, page: 1)
      check_rate_limit!
      @client.search_repositories(
        "stars:>1000",
        sort: "stars",
        order: "desc",
        per_page: per_page,
        page: page
      )
    rescue Octokit::TooManyRequests => e
      reset_at = @client.rate_limit.resets_at
      raise Github::RateLimitError.new(reset_at)
    end

    def commit_activity(full_name)
      check_rate_limit!
      @client.commit_activity_stats(full_name)
    rescue Octokit::Accepted
      # GitHub returns 202 when stats are being computed
      raise Github::StatsNotReadyError
    rescue Octokit::TooManyRequests
      reset_at = @client.rate_limit.resets_at
      raise Github::RateLimitError.new(reset_at)
    end

    def rate_limit
      @client.rate_limit
    end

    private

    def check_rate_limit!
      limit = @client.rate_limit
      if limit.remaining < RATE_LIMIT_BUFFER
        raise Github::RateLimitError.new(limit.resets_at)
      end
    end
  end

  class RateLimitError < StandardError
    attr_reader :reset_at

    def initialize(reset_at)
      @reset_at = reset_at
      super("GitHub API rate limit exceeded. Resets at #{reset_at}")
    end
  end

  class StatsNotReadyError < StandardError
    def initialize
      super("GitHub is computing stats (HTTP 202). Retry in 60s.")
    end
  end
end
