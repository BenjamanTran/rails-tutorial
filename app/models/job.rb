class Job < ApplicationRecord
  belongs_to :industry
  belongs_to :city
  searchable do
    text :name, stored: true, boost: 99
    text :description, stored: true, boost: 85
    text :work_name, stored: true, boost: 90 do |p|
      p.city&.name
    end
    text :industry_name, stored: true, boost: 89 do |p|
      p.industry.name
    end
    text :company_name, stored: true, boost: 79
    text :benefit, stored: true, boost: 69
    text :requirement, stored: true, boost: 59
    text :company_address, stored: true
    text :company_district, stored: true
    text :company_province, stored: true
    string :category_title, stored:true do |p|
      p.industry.name
    end
    integer :id , stored: true
    integer :industry_id , stored: true
    integer :city_id , stored: true
    
  end
end
