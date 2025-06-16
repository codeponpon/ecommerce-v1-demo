# app/models/inventory_item.rb
class InventoryItem < ApplicationRecord
  belongs_to :product
  belongs_to :order_item, optional: true
  
  include AASM
  
  aasm column: :status do
    state :available, initial: true
    state :soft_reserved    # Reserved in cart
    state :hard_reserved    # Reserved in confirmed order
    state :sold
    state :returned
    
    event :soft_reserve do
      transitions from: :available, to: :soft_reserved
    end
    
    event :hard_reserve do
      transitions from: [:available, :soft_reserved], to: :hard_reserved
    end
    
    event :sell do
      transitions from: :hard_reserved, to: :sold
    end
    
    event :release do
      transitions from: [:soft_reserved, :hard_reserved], to: :available
    end
    
    event :return_item do
      transitions from: :sold, to: :returned
    end
  end
  
  scope :available, -> { where(status: 'available') }
  scope :soft_reserved, -> { where(status: 'soft_reserved') }
  scope :hard_reserved, -> { where(status: 'hard_reserved') }
  
  # Auto-cleanup soft reservations after 30 minutes
  scope :expired_soft_reservations, -> { 
    soft_reserved.where('updated_at < ?', 30.minutes.ago) 
  }
end