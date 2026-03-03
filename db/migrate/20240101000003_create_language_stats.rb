class CreateLanguageStats < ActiveRecord::Migration[8.0]
  def change
    create_table :language_stats do |t|
      t.references :trend_snapshot, null: false, foreign_key: true
      t.string  :name, null: false
      t.integer :repo_count,  default: 0
      t.bigint  :total_stars, default: 0
      t.integer :avg_stars,   default: 0
      t.decimal :percentage,  precision: 5, scale: 2, default: 0.0
      t.timestamps
    end

    add_index :language_stats, [:trend_snapshot_id, :name], unique: true
    add_index :language_stats, :repo_count
  end
end
