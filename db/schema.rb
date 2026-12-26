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

ActiveRecord::Schema[8.1].define(version: 2026_12_26_110000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "absences", force: :cascade do |t|
    t.bigint "team_member_id", null: false
    t.date "starts_on", null: false
    t.date "ends_on", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["team_member_id", "starts_on"], name: "index_absences_on_team_member_id_and_starts_on"
    t.index ["team_member_id"], name: "index_absences_on_team_member_id"
  end

  create_table "change_requests", force: :cascade do |t|
    t.bigint "requester_seat_id", null: false
    t.bigint "requested_seat_id"
    t.bigint "requester_id", null: false
    t.bigint "counterpart_id", null: false
    t.string "state", default: "created", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["counterpart_id"], name: "index_change_requests_on_counterpart_id"
    t.index ["requested_seat_id"], name: "index_change_requests_on_requested_seat_id"
    t.index ["requester_id"], name: "index_change_requests_on_requester_id"
    t.index ["requester_seat_id"], name: "index_change_requests_on_requester_seat_id"
  end

  create_table "constraint_violations", force: :cascade do |t|
    t.bigint "optimization_run_id", null: false
    t.string "constraint_name", null: false
    t.string "level", null: false
    t.integer "score", default: 0, null: false
    t.bigint "team_member_id"
    t.bigint "training_session_id"
    t.bigint "training_seat_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "details", default: {}, null: false
    t.index ["optimization_run_id"], name: "index_constraint_violations_on_optimization_run_id"
    t.index ["team_member_id"], name: "index_constraint_violations_on_team_member_id"
    t.index ["training_seat_id"], name: "index_constraint_violations_on_training_seat_id"
    t.index ["training_session_id"], name: "index_constraint_violations_on_training_session_id"
  end

  create_table "optimization_rules", force: :cascade do |t|
    t.string "name_id", null: false
    t.string "default_level", default: "soft", null: false
    t.boolean "can_change_level", default: false, null: false
    t.integer "min_weight", default: 1, null: false
    t.integer "max_weight", default: 1000, null: false
    t.integer "default_weight", default: 1, null: false
    t.integer "default_tolerance"
    t.integer "order_no", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name_id"], name: "index_optimization_rules_on_name_id", unique: true
  end

  create_table "optimization_runs", force: :cascade do |t|
    t.bigint "season_id", null: false
    t.string "state", default: "queued", null: false
    t.text "input_yaml"
    t.text "result_yaml"
    t.text "log"
    t.text "error"
    t.string "score"
    t.boolean "feasible", default: false, null: false
    t.datetime "started_at"
    t.datetime "finished_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "kind", default: "solve", null: false
    t.index ["season_id"], name: "index_optimization_runs_on_season_id"
  end

  create_table "seasons", force: :cascade do |t|
    t.bigint "team_id", null: false
    t.string "name", null: false
    t.date "starts_on", null: false
    t.date "ends_on", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.date "absence_deadline", null: false
    t.boolean "send_absence_reminder_mails", default: false, null: false
    t.datetime "absence_reminder_sent_at"
    t.string "state", default: "locked", null: false
    t.index ["team_id"], name: "index_seasons_on_team_id"
  end

  create_table "solid_cable_messages", force: :cascade do |t|
    t.binary "channel", null: false
    t.binary "payload", null: false
    t.bigint "channel_hash", null: false
    t.datetime "created_at", null: false
    t.index ["channel_hash"], name: "index_solid_cable_messages_on_channel_hash"
    t.index ["created_at"], name: "index_solid_cable_messages_on_created_at"
  end

  create_table "solid_queue_batch_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.bigint "batch_id", null: false
    t.datetime "created_at", null: false
    t.index ["batch_id"], name: "index_solid_queue_batch_executions_on_batch_id"
    t.index ["job_id"], name: "index_solid_queue_batch_executions_on_job_id", unique: true
  end

  create_table "solid_queue_batches", force: :cascade do |t|
    t.string "active_job_batch_id"
    t.string "description"
    t.text "on_finish"
    t.text "on_success"
    t.text "on_failure"
    t.text "metadata"
    t.integer "total_jobs", default: 0, null: false
    t.integer "completed_jobs", default: 0, null: false
    t.integer "failed_jobs", default: 0, null: false
    t.datetime "enqueued_at"
    t.datetime "finished_at"
    t.datetime "failed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active_job_batch_id"], name: "index_solid_queue_batches_on_active_job_batch_id", unique: true
    t.index ["finished_at"], name: "index_solid_queue_batches_on_finished_at"
  end

  create_table "solid_queue_blocked_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.string "concurrency_key", null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.index ["concurrency_key", "priority", "job_id"], name: "index_solid_queue_blocked_executions_for_release"
    t.index ["expires_at", "concurrency_key"], name: "index_solid_queue_blocked_executions_for_maintenance"
    t.index ["job_id"], name: "index_solid_queue_blocked_executions_on_job_id", unique: true
  end

  create_table "solid_queue_claimed_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.bigint "process_id"
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_claimed_executions_on_job_id", unique: true
    t.index ["process_id", "job_id"], name: "index_solid_queue_claimed_executions_on_process_id_and_job_id"
  end

  create_table "solid_queue_failed_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.text "error"
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_failed_executions_on_job_id", unique: true
  end

  create_table "solid_queue_jobs", force: :cascade do |t|
    t.string "queue_name", null: false
    t.string "class_name", null: false
    t.text "arguments"
    t.integer "priority", default: 0, null: false
    t.string "active_job_id"
    t.datetime "scheduled_at"
    t.datetime "finished_at"
    t.string "concurrency_key"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "batch_id"
    t.index ["active_job_id"], name: "index_solid_queue_jobs_on_active_job_id"
    t.index ["batch_id"], name: "index_solid_queue_jobs_on_batch_id"
    t.index ["class_name"], name: "index_solid_queue_jobs_on_class_name"
    t.index ["finished_at"], name: "index_solid_queue_jobs_on_finished_at"
    t.index ["queue_name", "finished_at"], name: "index_solid_queue_jobs_for_filtering"
    t.index ["scheduled_at", "finished_at"], name: "index_solid_queue_jobs_for_alerting"
  end

  create_table "solid_queue_pauses", force: :cascade do |t|
    t.string "queue_name", null: false
    t.datetime "created_at", null: false
    t.index ["queue_name"], name: "index_solid_queue_pauses_on_queue_name", unique: true
  end

  create_table "solid_queue_processes", force: :cascade do |t|
    t.string "kind", null: false
    t.datetime "last_heartbeat_at", null: false
    t.bigint "supervisor_id"
    t.integer "pid", null: false
    t.string "hostname"
    t.text "metadata"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.index ["last_heartbeat_at"], name: "index_solid_queue_processes_on_last_heartbeat_at"
    t.index ["name", "supervisor_id"], name: "index_solid_queue_processes_on_name_and_supervisor_id", unique: true
    t.index ["supervisor_id"], name: "index_solid_queue_processes_on_supervisor_id"
  end

  create_table "solid_queue_ready_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_ready_executions_on_job_id", unique: true
    t.index ["priority", "job_id"], name: "index_solid_queue_poll_all"
    t.index ["queue_name", "priority", "job_id"], name: "index_solid_queue_poll_by_queue"
  end

  create_table "solid_queue_recurring_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "task_key", null: false
    t.datetime "run_at", null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_recurring_executions_on_job_id", unique: true
    t.index ["task_key", "run_at"], name: "index_solid_queue_recurring_executions_on_task_key_and_run_at", unique: true
  end

  create_table "solid_queue_recurring_tasks", force: :cascade do |t|
    t.string "key", null: false
    t.string "schedule", null: false
    t.string "command", limit: 2048
    t.string "class_name"
    t.text "arguments"
    t.string "queue_name"
    t.integer "priority", default: 0
    t.boolean "static", default: true, null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_solid_queue_recurring_tasks_on_key", unique: true
    t.index ["static"], name: "index_solid_queue_recurring_tasks_on_static"
  end

  create_table "solid_queue_scheduled_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.datetime "scheduled_at", null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_scheduled_executions_on_job_id", unique: true
    t.index ["scheduled_at", "priority", "job_id"], name: "index_solid_queue_dispatch_all"
  end

  create_table "solid_queue_semaphores", force: :cascade do |t|
    t.string "key", null: false
    t.integer "value", default: 1, null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expires_at"], name: "index_solid_queue_semaphores_on_expires_at"
    t.index ["key", "value"], name: "index_solid_queue_semaphores_on_key_and_value"
    t.index ["key"], name: "index_solid_queue_semaphores_on_key", unique: true
  end

  create_table "team_members", force: :cascade do |t|
    t.bigint "team_id", null: false
    t.bigint "user_id"
    t.string "firstname", null: false
    t.string "lastname", null: false
    t.string "email", null: false
    t.string "token", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "role", default: "user", null: false
    t.integer "play_percentage", default: 100, null: false
    t.string "play_mode", default: "percentage", null: false
    t.integer "minimum_trainings"
    t.integer "maximum_trainings"
    t.index ["team_id", "email"], name: "index_team_members_on_team_id_and_email", unique: true
    t.index ["team_id", "user_id"], name: "index_team_members_on_team_id_and_user_id", unique: true
    t.index ["team_id"], name: "index_team_members_on_team_id"
    t.index ["token"], name: "index_team_members_on_token", unique: true
    t.index ["user_id"], name: "index_team_members_on_user_id"
  end

  create_table "team_optimization_rules", force: :cascade do |t|
    t.bigint "team_id", null: false
    t.bigint "optimization_rule_id", null: false
    t.string "level", null: false
    t.integer "weight", null: false
    t.integer "tolerance"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["optimization_rule_id"], name: "index_team_optimization_rules_on_optimization_rule_id"
    t.index ["team_id", "optimization_rule_id"], name: "idx_on_team_id_optimization_rule_id_b5a4c62e94", unique: true
    t.index ["team_id"], name: "index_team_optimization_rules_on_team_id"
  end

  create_table "teams", force: :cascade do |t|
    t.string "url_identifier", null: false
    t.string "name", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["url_identifier"], name: "index_teams_on_url_identifier", unique: true
    t.index ["user_id"], name: "index_teams_on_user_id"
  end

  create_table "training_seats", force: :cascade do |t|
    t.bigint "training_session_id", null: false
    t.bigint "team_member_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "pinned", default: false, null: false
    t.index ["team_member_id"], name: "index_training_seats_on_team_member_id"
    t.index ["training_session_id", "team_member_id"], name: "index_training_seats_on_training_session_id_and_team_member_id", unique: true
    t.index ["training_session_id"], name: "index_training_seats_on_training_session_id"
  end

  create_table "training_sessions", force: :cascade do |t|
    t.bigint "season_id", null: false
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "participants", null: false
    t.decimal "price", precision: 8, scale: 2, default: "0.0", null: false
    t.index ["season_id", "starts_at"], name: "index_training_sessions_on_season_id_and_starts_at"
    t.index ["season_id"], name: "index_training_sessions_on_season_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.string "firstname", null: false
    t.string "lastname", null: false
    t.string "role", default: "user", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "locale", default: "de", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "absences", "team_members"
  add_foreign_key "change_requests", "team_members", column: "counterpart_id"
  add_foreign_key "change_requests", "team_members", column: "requester_id"
  add_foreign_key "change_requests", "training_seats", column: "requested_seat_id"
  add_foreign_key "change_requests", "training_seats", column: "requester_seat_id"
  add_foreign_key "constraint_violations", "optimization_runs"
  add_foreign_key "constraint_violations", "team_members", on_delete: :nullify
  add_foreign_key "constraint_violations", "training_seats", on_delete: :nullify
  add_foreign_key "constraint_violations", "training_sessions", on_delete: :nullify
  add_foreign_key "optimization_runs", "seasons"
  add_foreign_key "seasons", "teams"
  add_foreign_key "solid_queue_batch_executions", "solid_queue_batches", column: "batch_id", on_delete: :cascade
  add_foreign_key "solid_queue_batch_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_blocked_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_claimed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_failed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_ready_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_recurring_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_scheduled_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "team_members", "teams"
  add_foreign_key "team_members", "users"
  add_foreign_key "team_optimization_rules", "optimization_rules"
  add_foreign_key "team_optimization_rules", "teams"
  add_foreign_key "teams", "users"
  add_foreign_key "training_seats", "team_members"
  add_foreign_key "training_seats", "training_sessions"
  add_foreign_key "training_sessions", "seasons"
end
