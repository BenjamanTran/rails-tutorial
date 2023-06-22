class IndustriesController < ApplicationController
  def index
    @industries = Industry.all.order(count_job: :desc).page(params[:page]).per(28)
  end
end
