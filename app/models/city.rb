class City < ApplicationRecord
    searchable do
        text :name
      end
end