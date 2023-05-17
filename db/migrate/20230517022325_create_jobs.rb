class CreateJobs < ActiveRecord::Migration[7.0]
  def change
    create_table :jobs do |t|
      t.string :name
      t.text :benefit
      t.text :requirement
      t.string :salary
      t.string :type_job
      t.text :description
      t.string :company_id
      t.string :company_name
      t.string :company_address
      t.string :company_district
      t.string :company_province
      t.string :level
      t.string :work_place
      t.string :contact_email
      t.string :contact_name
      t.string :contact_phone
      t.timestamps
    end
  end
end
