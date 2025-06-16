# app/models/order_saga_step.rb
class OrderSagaStep < ApplicationRecord
  belongs_to :order
  
  include AASM
  
  aasm column: :status do
    state :pending, initial: true
    state :completed
    state :failed
    state :compensated
    
    event :complete do
      transitions from: :pending, to: :completed
    end
    
    event :fail do
      transitions from: :pending, to: :failed
    end
    
    event :compensate do
      transitions from: [:completed, :failed], to: :compensated
    end
  end
  
  validates :step_name, presence: true
  validates :step_data, presence: true
end