class IndustriesController < ApplicationController
  def index
    @industries = Industry.all.page(params[:page]).per(28)
  end
end
