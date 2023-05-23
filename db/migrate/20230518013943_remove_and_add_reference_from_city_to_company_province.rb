class RemoveAndAddReferenceFromCityToCompanyProvince < ActiveRecord::Migration[7.0]
  def change
    remove_column :jobs, :company_province
    add_reference :jobs, :city, index:true
  end
end
