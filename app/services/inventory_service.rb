# app/services/inventory_service.rb
class InventoryService
  class InsufficientInventoryError < StandardError; end
  
  def self.soft_reserve(product, quantity, order_item = nil)
    new.soft_reserve(product, quantity, order_item)
  end
  
  def self.hard_reserve(order_item)
    new.hard_reserve(order_item)
  end
  
  def self.release_reservations(order)
    new.release_reservations(order)
  end
  
  def soft_reserve(product, quantity, order_item = nil)
    ActiveRecord::Base.transaction do
      available_items = product.inventory_items.available.limit(quantity)
      
      if available_items.count < quantity
        raise InsufficientInventoryError, 
              "Only #{available_items.count} items available, requested #{quantity}"
      end
      
      available_items.each do |item|
        item.soft_reserve!
        item.update!(order_item: order_item) if order_item
      end
      
      # Schedule cleanup job (using ActiveJob)
      CleanupSoftReservationsJob.set(wait: 30.minutes).perform_later(product.id)
      
      available_items
    end
  end
  
  def hard_reserve(order_item)
    ActiveRecord::Base.transaction do
      # Convert soft reservations to hard reservations
      soft_reserved = order_item.product.inventory_items
                                .soft_reserved
                                .where(order_item: order_item)
                                .limit(order_item.quantity)
      
      if soft_reserved.count < order_item.quantity
        # Need to reserve additional items
        additional_needed = order_item.quantity - soft_reserved.count
        additional_items = order_item.product.inventory_items
                                   .available
                                   .limit(additional_needed)
        
        if additional_items.count < additional_needed
          raise InsufficientInventoryError, "Cannot hard reserve #{order_item.quantity} items"
        end
        
        additional_items.each { |item| item.hard_reserve! }
      end
      
      soft_reserved.each { |item| item.hard_reserve! }
    end
  end
  
  def release_reservations(order)
    order.order_items.each do |order_item|
      order_item.product.inventory_items
                .where(order_item: order_item)
                .each { |item| item.release! }
    end
  end
  
  def cleanup_expired_soft_reservations
    InventoryItem.expired_soft_reservations.each do |item|
      item.release!
      item.update!(order_item: nil)
    end
  end
end