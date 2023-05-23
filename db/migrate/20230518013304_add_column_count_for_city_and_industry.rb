class AddColumnCountForCityAndIndustry < ActiveRecord::Migration[7.0]
  def change
    add_column :cities, :count_job, :integer
    add_column :industries, :count_job, :integer
  end
end
