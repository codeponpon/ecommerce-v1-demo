# app/jobs/cleanup_soft_reservations_job.rb
class CleanupSoftReservationsJob < ApplicationJob
  queue_as :default
  
  def perform(product_id)
    product = Product.find(product_id)
    InventoryService.new.cleanup_expired_soft_reservations
  rescue ActiveRecord::RecordNotFound
    Rails.logger.warn "Product #{product_id} not found for cleanup"
  end
end