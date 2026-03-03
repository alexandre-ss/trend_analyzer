class TopicsController < ApplicationController
  def index
    @snapshot = TrendSnapshot.latest_for(selected_period)
    return if @snapshot.nil?

    @topic_trends = @snapshot.topic_trends.top(50)
    @max_count    = @topic_trends.maximum(:repo_count).to_f
  end
end
