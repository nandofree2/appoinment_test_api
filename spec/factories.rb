# frozen_string_literal: true

FactoryBot.define do
  factory :doctor do
    name { "Dr. Test" }
    specialization { "General Practitioner" }
  end

  factory :patient do
    name { "Test Patient" }
    phone { "+62812345678" }
  end

  factory :appointment do
    doctor
    patient
    start_time { Time.parse("2026-02-10T10:00:00+07:00") }
    end_time   { Time.parse("2026-02-10T10:30:00+07:00") }
    status_booking { "confirmed" }
  end
end
