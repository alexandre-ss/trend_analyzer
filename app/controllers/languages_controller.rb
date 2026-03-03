class LanguagesController < ApplicationController
  def index
    @snapshot = TrendSnapshot.latest_for(selected_period)
    return if @snapshot.nil?

    @language_stats = @snapshot.language_stats.by_repo_count
    @max_repo_count = @language_stats.maximum(:repo_count).to_f
  end
end
