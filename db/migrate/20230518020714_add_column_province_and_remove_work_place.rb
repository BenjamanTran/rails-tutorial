class AddColumnProvinceAndRemoveWorkPlace < ActiveRecord::Migration[7.0]
  def change
    remove_column :jobs, :work_place
    add_column :jobs, :company_province, :string
  end
end
