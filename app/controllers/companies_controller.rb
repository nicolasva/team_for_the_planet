# frozen_string_literal: true

class CompaniesController < ApplicationController
  before_action :set_company, only: %i[show edit update destroy]

  # GET /companies
  def index
    @companies = CompanyService.all
  end

  # GET /companies/:id
  def show; end

  # GET /companies/new
  def new
    @company = Company.new
  end

  # GET /companies/:id/edit
  def edit; end

  # POST /companies
  def create
    service = CompanyService.new
    @company = service.create(company_params, as_shareholder: params[:as_shareholder] == "1")

    if @company.persisted?
      redirect_to @company, notice: "Entreprise créée avec succès."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /companies/:id
  def update
    service = CompanyService.new(@company)

    if service.update(company_params).valid?
      redirect_to @company, notice: "Entreprise mise à jour avec succès."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /companies/:id
  def destroy
    CompanyService.new(@company).destroy
    redirect_to companies_path, notice: "Entreprise supprimée avec succès."
  end

  private

  def set_company
    @company = CompanyService.find(params[:id])
  end

  def company_params
    params.require(:company).permit(:name)
  end
end
