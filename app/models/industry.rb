class Industry < ApplicationRecord
  extend FriendlyId
  friendly_id :name, use: :slugged
  has_many :jobs
end
