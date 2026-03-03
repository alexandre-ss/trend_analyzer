class CreateTopicTrends < ActiveRecord::Migration[8.0]
  def change
    create_table :topic_trends do |t|
      t.references :trend_snapshot, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :repo_count,  default: 0
      t.bigint  :total_stars, default: 0
      t.timestamps
    end

    add_index :topic_trends, [:trend_snapshot_id, :name], unique: true
    add_index :topic_trends, :repo_count
  end
end
