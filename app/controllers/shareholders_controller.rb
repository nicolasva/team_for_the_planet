# frozen_string_literal: true

class ShareholdersController < ApplicationController
  before_action :set_shareholder, only: %i[show destroy]

  # GET /shareholders
  def index
    @shareholders = ShareholderService.all
  end

  # GET /shareholders/:id
  def show
    @share_purchases = @shareholder.share_purchases.order(purchased_at: :desc)
  end

  # GET /shareholders/new
  def new
    @individuals_without_shareholder = ShareholderService.individuals_without_shareholder
    @companies_without_shareholder = ShareholderService.companies_without_shareholder
  end

  # POST /shareholders
  def create
    ownerable = find_ownerable

    if ownerable.nil?
      redirect_to new_shareholder_path, alert: "Veuillez sélectionner un individu ou une entreprise."
      return
    end

    service = ShareholderService.new
    @shareholder = service.create(ownerable)

    if @shareholder.persisted?
      redirect_to @shareholder, notice: "Actionnaire créé avec succès."
    else
      redirect_to new_shareholder_path, alert: @shareholder.errors.full_messages.join(", ")
    end
  end

  # DELETE /shareholders/:id
  def destroy
    ShareholderService.new(@shareholder).destroy
    redirect_to shareholders_path, notice: "Actionnaire supprimé avec succès."
  end

  private

  def set_shareholder
    @shareholder = ShareholderService.find(params[:id])
  end

  def find_ownerable
    if params[:individual_id].present?
      IndividualService.find(params[:individual_id])
    elsif params[:company_id].present?
      CompanyService.find(params[:company_id])
    end
  end
end
