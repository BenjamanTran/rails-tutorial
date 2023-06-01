class CreateApplies < ActiveRecord::Migration[7.0]
  def change
    create_table :applies do |t|
      t.string :full_name
      t.string :email
      t.string :cv
      t.bigint :job_id
      t.bigint :user_id
      t.timestamps
    end
  end
end
