# frozen_string_literal: true

require "rails_helper"

RSpec.describe Appointment, type: :model do
  let(:doctor)  { create(:doctor) }
  let(:patient) { create(:patient) }

  describe "validations" do
    it "is valid with valid attributes" do
      appt = build(:appointment, doctor: doctor, patient: patient)
      expect(appt).to be_valid
    end

    it "requires start_time" do
      appt = build(:appointment, doctor: doctor, patient: patient, start_time: nil)
      expect(appt).not_to be_valid
      expect(appt.errors[:start_time]).to include("can't be blank")
    end

    it "requires end_time" do
      appt = build(:appointment, doctor: doctor, patient: patient, end_time: nil)
      expect(appt).not_to be_valid
      expect(appt.errors[:end_time]).to include("can't be blank")
    end

    it "rejects end_time equal to start_time" do
      t = Time.parse("2026-02-10T10:00:00+07:00")
      appt = build(:appointment, doctor: doctor, patient: patient, start_time: t, end_time: t)
      expect(appt).not_to be_valid
      expect(appt.errors[:end_time]).to include("must be after start_time")
    end

    it "rejects end_time before start_time" do
      appt = build(:appointment, doctor: doctor, patient: patient,
                    start_time: Time.parse("2026-02-10T11:00:00+07:00"),
                    end_time:   Time.parse("2026-02-10T10:00:00+07:00"))
      expect(appt).not_to be_valid
    end

    it "rejects invalid status_booking" do
      appt = build(:appointment, doctor: doctor, patient: patient, status_booking: "pending")
      expect(appt).not_to be_valid
    end
  end

  describe "overlap prevention" do
    before do
      create(:appointment, doctor: doctor, patient: patient,
             start_time: Time.parse("2026-02-10T10:00:00+07:00"),
             end_time:   Time.parse("2026-02-10T10:30:00+07:00"))
    end

    it "rejects a fully overlapping appointment for the same doctor" do
      appt = build(:appointment, doctor: doctor,
                    start_time: Time.parse("2026-02-10T10:00:00+07:00"),
                    end_time:   Time.parse("2026-02-10T10:30:00+07:00"))
      expect(appt).not_to be_valid
      expect(appt.errors[:base]).to include("Doctor already has an appointment during this time slot")
    end

    it "rejects a partially overlapping appointment (starts during existing)" do
      appt = build(:appointment, doctor: doctor,
                    start_time: Time.parse("2026-02-10T10:15:00+07:00"),
                    end_time:   Time.parse("2026-02-10T10:45:00+07:00"))
      expect(appt).not_to be_valid
    end

    it "rejects a partially overlapping appointment (ends during existing)" do
      appt = build(:appointment, doctor: doctor,
                    start_time: Time.parse("2026-02-10T09:45:00+07:00"),
                    end_time:   Time.parse("2026-02-10T10:15:00+07:00"))
      expect(appt).not_to be_valid
    end

    it "rejects an encompassing appointment" do
      appt = build(:appointment, doctor: doctor,
                    start_time: Time.parse("2026-02-10T09:00:00+07:00"),
                    end_time:   Time.parse("2026-02-10T11:00:00+07:00"))
      expect(appt).not_to be_valid
    end

    it "allows a non-overlapping appointment for the same doctor" do
      appt = build(:appointment, doctor: doctor,
                    start_time: Time.parse("2026-02-10T10:30:00+07:00"),
                    end_time:   Time.parse("2026-02-10T11:00:00+07:00"))
      expect(appt).to be_valid
    end

    it "allows overlapping appointment for a different doctor" do
      other_doctor = create(:doctor, name: "Dr. Other")
      appt = build(:appointment, doctor: other_doctor,
                    start_time: Time.parse("2026-02-10T10:00:00+07:00"),
                    end_time:   Time.parse("2026-02-10T10:30:00+07:00"))
      expect(appt).to be_valid
    end
  end
end
