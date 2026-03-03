class CreateRepositories < ActiveRecord::Migration[8.0]
  def change
    create_table :repositories do |t|
      t.references :trend_snapshot, null: false, foreign_key: true
      t.bigint  :github_id, null: false
      t.string  :full_name, null: false
      t.text    :description
      t.string  :url
      t.string  :homepage
      t.integer :stars_count,       default: 0
      t.integer :forks_count,       default: 0
      t.integer :watchers_count,    default: 0
      t.integer :open_issues_count, default: 0
      t.string  :primary_language
      t.string  :topics, array: true, default: []
      t.datetime :pushed_at
      t.timestamps
    end

    add_index :repositories, :github_id
    add_index :repositories, :primary_language
    add_index :repositories, :stars_count
    add_index :repositories, [:trend_snapshot_id, :stars_count]
  end
end
