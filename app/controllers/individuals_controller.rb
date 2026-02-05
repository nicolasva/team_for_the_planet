# frozen_string_literal: true

class IndividualsController < ApplicationController
  before_action :set_individual, only: %i[show edit update destroy]

  # GET /individuals
  def index
    @individuals = IndividualService.all
  end

  # GET /individuals/:id
  def show; end

  # GET /individuals/new
  def new
    @individual = Individual.new
  end

  # GET /individuals/:id/edit
  def edit; end

  # POST /individuals
  def create
    service = IndividualService.new
    @individual = service.create(individual_params, as_shareholder: params[:as_shareholder] == "1")

    if @individual.persisted?
      redirect_to @individual, notice: "Individu créé avec succès."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /individuals/:id
  def update
    service = IndividualService.new(@individual)

    if service.update(individual_params).valid?
      redirect_to @individual, notice: "Individu mis à jour avec succès."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /individuals/:id
  def destroy
    IndividualService.new(@individual).destroy
    redirect_to individuals_path, notice: "Individu supprimé avec succès."
  end

  private

  def set_individual
    @individual = IndividualService.find(params[:id])
  end

  def individual_params
    params.require(:individual).permit(:first_name, :last_name)
  end
end
