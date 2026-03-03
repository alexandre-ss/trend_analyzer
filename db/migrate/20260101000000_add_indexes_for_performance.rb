class AddIndexesForPerformance < ActiveRecord::Migration[8.0]
  def change
    add_index :repositories, :github_id unless index_exists?(:repositories, :github_id)
    add_index :repositories, :trend_snapshot_id unless index_exists?(:repositories, :trend_snapshot_id)

    unless index_exists?(:commit_activities, [:repository_id, :week_timestamp], name: "index_commit_activities_on_repo_and_week")
      add_index :commit_activities, [:repository_id, :week_timestamp], unique: true, name: "index_commit_activities_on_repo_and_week"
    end
    add_index :commit_activities, :repository_id unless index_exists?(:commit_activities, :repository_id)

    unless index_exists?(:language_stats, [:trend_snapshot_id, :name], name: "index_language_stats_on_snapshot_and_name")
      add_index :language_stats, [:trend_snapshot_id, :name], unique: true, name: "index_language_stats_on_snapshot_and_name"
    end
    add_index :language_stats, :trend_snapshot_id unless index_exists?(:language_stats, :trend_snapshot_id)

    unless index_exists?(:topic_trends, [:trend_snapshot_id, :name], name: "index_topic_trends_on_snapshot_and_name")
      add_index :topic_trends, [:trend_snapshot_id, :name], unique: true, name: "index_topic_trends_on_snapshot_and_name"
    end
    add_index :topic_trends, :trend_snapshot_id unless index_exists?(:topic_trends, :trend_snapshot_id)

    add_index :trend_snapshots, :period unless index_exists?(:trend_snapshots, :period)
    add_index :trend_snapshots, :captured_at unless index_exists?(:trend_snapshots, :captured_at)
  end
end
