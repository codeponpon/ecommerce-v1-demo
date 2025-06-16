# app/workers/cleanup_soft_reservations_worker.rb
class CleanupSoftReservationsWorker
  include Sidekiq::Worker
  sidekiq_options queue: :default, retry: 3
  
  def perform(product_id)
    product = Product.find(product_id)
    InventoryService.new.cleanup_expired_soft_reservations
  end
end

# Then in inventory_service.rb, you could use:
# CleanupSoftReservationsWorker.perform_in(30.minutes, product.id)