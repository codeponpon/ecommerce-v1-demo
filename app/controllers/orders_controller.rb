# app/controllers/orders_controller.rb
class OrdersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_order, only: [:show, :checkout]
  
  def create
    @order = current_user.orders.build(order_params)
    @order.calculate_total
    
    if @order.save
      # Soft reserve inventory immediately
      reserve_cart_inventory
      render json: { status: 'created', order_id: @order.id }
    else
      render json: { errors: @order.errors }, status: :unprocessable_entity
    end
  end
  
  def checkout
    if @order.cart?
      # Start the saga process
      ProcessOrderJob.perform_later(@order.id)
      render json: { status: 'processing', order_id: @order.id }
    else
      render json: { error: 'Order cannot be processed' }, status: :unprocessable_entity
    end
  end
  
  def show
    render json: {
      order: @order,
      status: @order.status,
      total: @order.total.format,
      items: @order.order_items.includes(:product)
    }
  end
  
  private
  
  def set_order
    @order = current_user.orders.find(params[:id])
  end
  
  def order_params
    params.require(:order).permit(
      order_items_attributes: [:product_id, :quantity, :unit_price_cents]
    )
  end
  
  def reserve_cart_inventory
    @order.order_items.each do |order_item|
      begin
        InventoryService.soft_reserve(
          order_item.product, 
          order_item.quantity, 
          order_item
        )
      rescue InventoryService::InsufficientInventoryError => e
        # Handle inventory shortage
        @order.destroy
        render json: { error: e.message }, status: :unprocessable_entity
        return
      end
    end
  end
end