# app/services/order_processing_saga.rb
class OrderProcessingSaga
  STEPS = [
    'inventory_reservation',
    'payment_processing', 
    'order_confirmation',
    'inventory_commitment'
  ].freeze
  
  def initialize(order)
    @order = order
  end
  
  def execute
    STEPS.each do |step_name|
      execute_step(step_name)
    end
  rescue => e
    Rails.logger.error "Saga failed for order #{@order.id}: #{e.message}"
    compensate
    raise e
  end
  
  private
  
  def execute_step(step_name)
    saga_step = create_saga_step(step_name)
    
    begin
      case step_name
      when 'inventory_reservation'
        reserve_inventory
      when 'payment_processing'
        process_payment
      when 'order_confirmation'
        confirm_order
      when 'inventory_commitment'
        commit_inventory
      end
      
      saga_step.complete!
    rescue => e
      saga_step.fail!
      raise e
    end
  end
  
  def create_saga_step(step_name)
    @order.order_saga_steps.create!(
      step_name: step_name,
      step_data: { timestamp: Time.current },
      status: 'pending'
    )
  end
  
  def reserve_inventory
    @order.order_items.each do |order_item|
      InventoryService.hard_reserve(order_item)
    end
    @order.reserve_inventory!
  end
  
  def process_payment
    @order.start_payment!
    
    # Simulate payment processing
    payment_result = PaymentService.charge(
      amount: @order.total_cents,
      source: @order.payment_token
    )
    
    if payment_result.success?
      @order.complete_payment!
    else
      raise PaymentService::PaymentError, payment_result.error_message
    end
  end
  
  def confirm_order
    @order.update!(confirmed_at: Time.current)
    OrderConfirmationMailer.order_confirmed(@order).deliver_later
  end
  
  def commit_inventory
    @order.order_items.each do |order_item|
      order_item.product.inventory_items
                .where(order_item: order_item)
                .each { |item| item.sell! }
    end
    @order.fulfill!
  end
  
  def compensate
    # Execute compensation in reverse order
    completed_steps = @order.order_saga_steps.completed.order(created_at: :desc)
    
    completed_steps.each do |saga_step|
      compensate_step(saga_step)
    end
    
    @order.fail!
  end
  
  def compensate_step(saga_step)
    case saga_step.step_name
    when 'inventory_reservation'
      InventoryService.release_reservations(@order)
    when 'payment_processing'
      PaymentService.refund(@order.payment_id) if @order.payment_id
    when 'order_confirmation'
      OrderCancellationMailer.order_cancelled(@order).deliver_later
    when 'inventory_commitment'
      # Return items to inventory
      @order.order_items.each do |order_item|
        order_item.product.inventory_items
                  .where(order_item: order_item)
                  .each { |item| item.return_item! }
      end
    end
    
    saga_step.compensate!
  end
end