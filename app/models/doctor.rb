class Doctor
  include Mongoid::Document
  include Mongoid::Timestamps

  field :name, type: String
  field :specialization, type: String

  has_many :appointments, dependent: :restrict_with_error

  validates :name, presence: true
  validates :specialization, presence: true
end
