# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_03_03_130918) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "commit_activities", force: :cascade do |t|
    t.integer "additions", default: 0
    t.integer "commit_count", default: 0
    t.datetime "created_at", null: false
    t.integer "deletions", default: 0
    t.datetime "fetched_at"
    t.bigint "repository_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "week_timestamp", null: false
    t.index ["repository_id", "week_timestamp"], name: "index_commit_activities_on_repo_and_week", unique: true
    t.index ["repository_id", "week_timestamp"], name: "index_commit_activities_on_repository_id_and_week_timestamp", unique: true
    t.index ["repository_id"], name: "index_commit_activities_on_repository_id"
    t.index ["week_timestamp"], name: "index_commit_activities_on_week_timestamp"
  end

  create_table "language_stats", force: :cascade do |t|
    t.integer "avg_stars", default: 0
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.decimal "percentage", precision: 5, scale: 2, default: "0.0"
    t.integer "repo_count", default: 0
    t.bigint "total_stars", default: 0
    t.bigint "trend_snapshot_id", null: false
    t.datetime "updated_at", null: false
    t.index ["repo_count"], name: "index_language_stats_on_repo_count"
    t.index ["trend_snapshot_id", "name"], name: "index_language_stats_on_snapshot_and_name", unique: true
    t.index ["trend_snapshot_id", "name"], name: "index_language_stats_on_trend_snapshot_id_and_name", unique: true
    t.index ["trend_snapshot_id"], name: "index_language_stats_on_trend_snapshot_id"
  end

  create_table "repositories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "forks_count", default: 0
    t.string "full_name", null: false
    t.bigint "github_id", null: false
    t.string "homepage"
    t.integer "open_issues_count", default: 0
    t.string "primary_language"
    t.datetime "pushed_at"
    t.integer "stars_count", default: 0
    t.string "topics", default: [], array: true
    t.bigint "trend_snapshot_id", null: false
    t.datetime "updated_at", null: false
    t.string "url"
    t.integer "watchers_count", default: 0
    t.index ["github_id"], name: "index_repositories_on_github_id"
    t.index ["primary_language"], name: "index_repositories_on_primary_language"
    t.index ["stars_count"], name: "index_repositories_on_stars_count"
    t.index ["trend_snapshot_id", "stars_count"], name: "index_repositories_on_trend_snapshot_id_and_stars_count"
    t.index ["trend_snapshot_id"], name: "index_repositories_on_trend_snapshot_id"
  end

  create_table "topic_trends", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "repo_count", default: 0
    t.bigint "total_stars", default: 0
    t.bigint "trend_snapshot_id", null: false
    t.datetime "updated_at", null: false
    t.index ["repo_count"], name: "index_topic_trends_on_repo_count"
    t.index ["trend_snapshot_id", "name"], name: "index_topic_trends_on_snapshot_and_name", unique: true
    t.index ["trend_snapshot_id", "name"], name: "index_topic_trends_on_trend_snapshot_id_and_name", unique: true
    t.index ["trend_snapshot_id"], name: "index_topic_trends_on_trend_snapshot_id"
  end

  create_table "trend_snapshots", force: :cascade do |t|
    t.datetime "captured_at", null: false
    t.datetime "created_at", null: false
    t.string "period", null: false
    t.jsonb "raw_data", default: {}
    t.datetime "updated_at", null: false
    t.index ["captured_at"], name: "index_trend_snapshots_on_captured_at"
    t.index ["period", "captured_at"], name: "index_trend_snapshots_on_period_and_captured_at"
    t.index ["period"], name: "index_trend_snapshots_on_period"
  end

  add_foreign_key "commit_activities", "repositories"
  add_foreign_key "language_stats", "trend_snapshots"
  add_foreign_key "repositories", "trend_snapshots"
  add_foreign_key "topic_trends", "trend_snapshots"
end
