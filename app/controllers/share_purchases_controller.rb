# frozen_string_literal: true

class SharePurchasesController < ApplicationController
  before_action :set_shareholder, only: %i[index new create]
  before_action :set_share_purchase, only: %i[show edit update destroy confirm]

  # GET /shareholders/:shareholder_id/share_purchases
  def index
    @share_purchases = @shareholder.share_purchases.order(purchased_at: :desc)
  end

  # GET /share_purchases/:id
  def show; end

  # GET /shareholders/:shareholder_id/share_purchases/new
  def new
    @share_purchase = @shareholder.share_purchases.new(purchased_at: Date.current)
  end

  # GET /share_purchases/:id/edit
  def edit; end

  # POST /shareholders/:shareholder_id/share_purchases
  def create
    service = SharePurchaseService.new
    @share_purchase = service.create(@shareholder, share_purchase_params)

    if @share_purchase.persisted?
      redirect_to @shareholder, notice: "Achat de parts créé avec succès."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /share_purchases/:id
  def update
    service = SharePurchaseService.new(@share_purchase)

    if service.update(share_purchase_params).valid?
      redirect_to @share_purchase.shareholder, notice: "Achat de parts mis à jour avec succès."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /share_purchases/:id
  def destroy
    shareholder = @share_purchase.shareholder
    SharePurchaseService.new(@share_purchase).destroy
    redirect_to shareholder, notice: "Achat de parts supprimé avec succès."
  end

  # PATCH /share_purchases/:id/confirm
  def confirm
    SharePurchaseService.new(@share_purchase).confirm
    redirect_to @share_purchase.shareholder, notice: "Achat confirmé avec succès."
  end

  private

  def set_shareholder
    @shareholder = ShareholderService.find(params[:shareholder_id])
  end

  def set_share_purchase
    @share_purchase = SharePurchaseService.find(params[:id])
  end

  def share_purchase_params
    params.require(:share_purchase).permit(:quantity, :purchased_at, :status)
  end
end
