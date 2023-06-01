class Apply < ApplicationRecord
  belongs_to :job
  belongs_to :user

  validates :full_name, length: { maximum: 200 }, presence: true
  validates :email, presence: true
end
