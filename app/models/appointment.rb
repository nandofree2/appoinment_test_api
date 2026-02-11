class Appointment
  include Mongoid::Document
  include Mongoid::Timestamps

  field :start_time,      type: Time
  field :end_time,        type: Time
  field :status_booking,          type: String, default: "confirmed"
  field :idempotency_key, type: String

  belongs_to :doctor
  belongs_to :patient

  index({ doctor_id: 1, start_time: 1, end_time: 1 }, unique: true)
  index({ doctor_id: 1, start_time: 1 })
  index({ doctor_id: 1, end_time: 1 })

  index(
    { idempotency_key: 1 },
    unique: true,
    sparse: true,
    name: "index_idempotency_key"
  )

  validates :start_time, presence: true
  validates :end_time,   presence: true
  validates :status_booking,     inclusion: { in: %w[confirmed cancelled] }

  validate :end_time_after_start_time
  validate :no_overlapping_appointment

  scope :confirmed, -> { where(status_booking: "confirmed") }

  private

  def end_time_after_start_time
    return if start_time.blank? || end_time.blank?

    if end_time <= start_time
      errors.add(:end_time, "must be after start_time")
    end
  end

  def no_overlapping_appointment
    return if doctor_id.blank? || start_time.blank? || end_time.blank?

    overlapping = Appointment.confirmed.where(
      doctor_id: doctor_id,
      :id.ne   => id,
      :start_time.lt => end_time,
      :end_time.gt   => start_time
    )

    if overlapping.exists?
      errors.add(:base, "Doctor already has an appointment during this time slot")
    end
  end
end
