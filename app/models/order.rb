# app/models/order.rb
class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items
  has_many :order_saga_steps, dependent: :destroy
  
  monetize :total_cents
  
  # Allow orders to be created without total initially
  validates :total_cents, presence: true, numericality: { greater_than_or_equal_to: 0 }, unless: :cart?
  
  include AASM
  
  aasm column: :status do
    state :cart, initial: true
    state :inventory_reserved
    state :payment_pending
    state :payment_processing
    state :paid
    state :fulfilled
    state :cancelled
    state :failed
    
    event :reserve_inventory do
      transitions from: :cart, to: :inventory_reserved
    end
    
    event :start_payment do
      transitions from: :inventory_reserved, to: :payment_pending
    end
    
    event :process_payment do
      transitions from: :payment_pending, to: :payment_processing
    end
    
    event :complete_payment do
      transitions from: :payment_processing, to: :paid
    end
    
    event :fulfill do
      transitions from: :paid, to: :fulfilled
    end
    
    event :cancel do
      transitions from: [:cart, :inventory_reserved, :payment_pending], to: :cancelled
    end
    
    event :fail do
      transitions to: :failed
    end
  end
  
  def calculate_total
    self.total_cents = order_items.sum { |item| item.quantity * item.unit_price_cents }
    save! if persisted?
    total_cents
  end
  
  # Factory method to create order with items
  def self.create_with_items(user:, items_data:)
    transaction do
      order = create!(user: user, status: 'cart', total_cents: 0)
      
      items_data.each do |item_data|
        order.order_items.create!(
          product: item_data[:product],
          quantity: item_data[:quantity],
          unit_price_cents: item_data[:unit_price_cents]
        )
      end
      
      order.calculate_total
      order
    end
  end
  
  # Callback to calculate total when order items change
  after_save :recalculate_total_if_needed
  
  private
  
  def recalculate_total_if_needed
    # Only recalculate if we have order items and total hasn't been set
    if order_items.any? && (total_cents.nil? || total_cents == 0)
      calculate_total
    end
  end
end