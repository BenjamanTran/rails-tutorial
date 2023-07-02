class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  has_many :applies
  has_many :favorites
  has_many :jobs, through: %i[favorites applies histories]
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :confirmable
  mount_uploader :cv, CvUploader
  validates :full_name, length: { maximum: 200 }, presence: true
  validates :password, length: { minimum: 8 }, confirmation: true
  validates :email, presence: true, length: { maximum: 200 }
  def send_devise_notification(notification, *args)
    devise_mailer.delay(run_at: 5.seconds.from_now).send(notification, self, *args)
  end
  # handle_asynchronously :send_reset_password_instructions
  # handle_asynchronously :send_confirmation_instructions
  # handle_asynchronously :send_on_create_confirmation_instructions
  # def send_reset_password_instructions
  #   Devise::Mailer.delay(run_at: 5.seconds.from_now).reset_password_instructions(self)
  # end

  # def send_confirmation_instructions
  #   Devise::Mailer.delay(run_at: 5.seconds.from_now).confirmation_instructions(self)
  # end

  # def send_on_create_confirmation_instructions
  #   Devise::Mailer.delay(run_at: 5.seconds.from_now).confirmation_instructions(self)
  # end
end
