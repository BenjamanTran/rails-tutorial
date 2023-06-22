class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  has_many :applies
  has_many :favorites
  has_many :jobs, through: [:favorites, :applies, :histories]
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :confirmable
  mount_uploader :cv, CvUploader
  validates :full_name, length: { maximum: 200 },presence: true
  validates :password, length: { minimum: 8 }, confirmation: true
  validates :email, presence: true, length: { maximum: 200 }
end
