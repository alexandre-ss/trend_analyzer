class RepositoriesController < ApplicationController
  def index
    @snapshot = TrendSnapshot.latest_for(selected_period)
    return if @snapshot.nil?

    @repositories = @snapshot.repositories
                             .by_stars
                             .then { |r| filter_by_language(r) }
                             .then { |r| filter_by_topic(r) }

    @languages = @snapshot.repositories
                          .where.not(primary_language: nil)
                          .distinct
                          .pluck(:primary_language)
                          .sort
  end

  def show
    @repository = Repository.find(params[:id])
    @commit_history = @repository.commit_activities
                                  .order(week_timestamp: :desc)
                                  .limit(52)
  end

  private

  def filter_by_language(scope)
    return scope unless params[:language].present?
    scope.by_language(params[:language])
  end

  def filter_by_topic(scope)
    return scope unless params[:topic].present?
    scope.where("? = ANY(topics)", params[:topic])
  end
end
