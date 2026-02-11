class Patient
  include Mongoid::Document
  include Mongoid::Timestamps

  field :name, type: String
  field :phone, type: String

  has_many :appointments, dependent: :restrict_with_error

  validates :name, presence: true
  validates :phone, presence: true
end
