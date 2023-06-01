class AppliesController < ApplicationController
  before_action :authenticate_user!

  def new_apply
    @apply=Apply.new
    @apply.job_id = params[:job_id]
    @apply.user_id = current_user.id
  end
  def confirm_apply
    render 'applies/confirm_apply'
  end
end
