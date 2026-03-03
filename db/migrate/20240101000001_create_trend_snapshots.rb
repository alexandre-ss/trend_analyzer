class CreateTrendSnapshots < ActiveRecord::Migration[8.0]
  def change
    create_table :trend_snapshots do |t|
      t.datetime :captured_at, null: false
      t.string   :period, null: false  # daily, weekly, monthly
      t.jsonb    :raw_data, default: {}
      t.timestamps
    end

    add_index :trend_snapshots, [:period, :captured_at]
    add_index :trend_snapshots, :captured_at
  end
end
