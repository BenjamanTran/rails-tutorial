class CitiesController < ApplicationController
    def index
        @city_list=City.all.where.not(name: 'Khac').order(count_job: :desc)
        @orther_city=City.find_by(name: 'Khac')
    end
end