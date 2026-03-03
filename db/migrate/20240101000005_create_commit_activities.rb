class CreateCommitActivities < ActiveRecord::Migration[8.0]
  def change
    create_table :commit_activities do |t|
      t.references :repository, null: false, foreign_key: true
      t.bigint  :week_timestamp, null: false
      t.integer :commit_count, default: 0
      t.integer :additions,    default: 0
      t.integer :deletions,    default: 0
      t.datetime :fetched_at
      t.timestamps
    end

    add_index :commit_activities, [:repository_id, :week_timestamp], unique: true
    add_index :commit_activities, :week_timestamp
  end
end
