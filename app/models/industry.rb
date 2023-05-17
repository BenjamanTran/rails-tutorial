class Industry < ApplicationRecord
  has_many :jobs
  searchable do
    text :name
  end
end
