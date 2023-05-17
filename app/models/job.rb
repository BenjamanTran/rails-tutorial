class Job < ApplicationRecord
  belongs_to :industry
  searchable do
    text :name
    text :description
    text :requirement
    text :company_name
    text :work_place
    text :company_address
    text :company_district
    text :company_province
  end
end
