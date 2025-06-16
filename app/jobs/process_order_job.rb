# app/jobs/process_order_job.rb
class ProcessOrderJob < ApplicationJob
  queue_as :critical
  
  def perform(order_id)
    order = Order.find(order_id)
    OrderProcessingSaga.new(order).execute
  rescue ActiveRecord::RecordNotFound
    Rails.logger.error "Order #{order_id} not found for processing"
  rescue => e
    Rails.logger.error "Order processing failed: #{e.message}"
    # Optionally notify error tracking service
    raise e
  end
end