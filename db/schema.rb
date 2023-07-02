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

ActiveRecord::Schema[7.0].define(version: 20_230_627_033_409) do
  create_table 'admins', charset: 'utf8mb4', collation: 'utf8mb4_general_ci', force: :cascade do |t|
    t.string 'username'
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.string 'password_digest'
  end

  create_table 'applies', charset: 'utf8mb4', collation: 'utf8mb4_general_ci', force: :cascade do |t|
    t.string 'full_name'
    t.string 'email'
    t.string 'cv'
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.bigint 'job_id'
    t.bigint 'user_id'
    t.index ['job_id'], name: 'index_applies_on_job_id'
    t.index ['user_id'], name: 'index_applies_on_user_id'
  end

  create_table 'cities', charset: 'utf8mb4', collation: 'utf8mb4_general_ci', force: :cascade do |t|
    t.string 'name'
    t.string 'slug'
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.integer 'count_job'
    t.index ['name'], name: 'index_cities_on_name', unique: true
  end

  create_table 'delayed_jobs', charset: 'utf8mb4', collation: 'utf8mb4_general_ci', force: :cascade do |t|
    t.integer 'priority', default: 0, null: false
    t.integer 'attempts', default: 0, null: false
    t.text 'handler', null: false
    t.text 'last_error'
    t.datetime 'run_at'
    t.datetime 'locked_at'
    t.datetime 'failed_at'
    t.string 'locked_by'
    t.string 'queue'
    t.datetime 'created_at'
    t.datetime 'updated_at'
    t.index %w[priority run_at], name: 'delayed_jobs_priority'
  end

  create_table 'favorites', charset: 'utf8mb4', collation: 'utf8mb4_general_ci', force: :cascade do |t|
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.bigint 'job_id'
    t.bigint 'user_id'
    t.index ['job_id'], name: 'index_favorites_on_job_id'
    t.index ['user_id'], name: 'index_favorites_on_user_id'
  end

  create_table 'histories', charset: 'utf8mb4', collation: 'utf8mb4_general_ci', force: :cascade do |t|
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.bigint 'job_id'
    t.bigint 'user_id'
    t.index ['job_id'], name: 'index_histories_on_job_id'
    t.index ['user_id'], name: 'index_histories_on_user_id'
  end

  create_table 'histories_createe_histories', charset: 'utf8mb4', collation: 'utf8mb4_general_ci', force: :cascade do |t|
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
  end

  create_table 'industries', charset: 'utf8mb4', collation: 'utf8mb4_general_ci', force: :cascade do |t|
    t.string 'name'
    t.string 'slug'
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.integer 'count_job'
    t.index ['name'], name: 'index_industries_on_name', unique: true
  end

  create_table 'jobs', charset: 'utf8mb4', collation: 'utf8mb4_general_ci', force: :cascade do |t|
    t.string 'name'
    t.text 'benefit'
    t.text 'requirement'
    t.string 'salary'
    t.string 'type_job'
    t.text 'description'
    t.string 'company_id'
    t.string 'company_name'
    t.string 'company_address'
    t.string 'company_district'
    t.string 'level'
    t.string 'contact_email'
    t.string 'contact_name'
    t.string 'contact_phone'
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.bigint 'industry_id'
    t.bigint 'city_id'
    t.string 'company_province'
    t.index ['city_id'], name: 'index_jobs_on_city_id'
    t.index ['industry_id'], name: 'index_jobs_on_industry_id'
  end

  create_table 'users', charset: 'utf8mb4', collation: 'utf8mb4_general_ci', force: :cascade do |t|
    t.string 'email', default: '', null: false
    t.string 'encrypted_password', default: '', null: false
    t.string 'reset_password_token'
    t.datetime 'reset_password_sent_at'
    t.datetime 'remember_created_at'
    t.string 'confirmation_token'
    t.datetime 'confirmed_at'
    t.datetime 'confirmation_sent_at'
    t.string 'unconfirmed_email'
    t.integer 'failed_attempts', default: 0, null: false
    t.string 'unlock_token'
    t.datetime 'locked_at'
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.string 'cv'
    t.string 'full_name'
    t.index ['email'], name: 'index_users_on_email', unique: true
    t.index ['reset_password_token'], name: 'index_users_on_reset_password_token', unique: true
  end
end
