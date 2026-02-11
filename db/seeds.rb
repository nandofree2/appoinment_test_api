puts "Create doctors..."
doctors = [
  { name: "Dr. Andi Wijaya",    specialization: "General Practitioner" },
  { name: "Dr. Siti Rahma",     specialization: "Dermatologist" },
  { name: "Dr. Budi Santoso",   specialization: "Pediatrician" }
]

doctors.each do |attrs|
  doctor = Doctor.find_or_create_by(name: attrs[:name]) do |d|
    d.specialization = attrs[:specialization]
  end
  puts "  → #{doctor.name} (#{doctor.id})"
end

puts "\nCreate patients..."
patients = [
  { name: "John Doe",   phone: "+62812345678" },
  { name: "Jane Smith",  phone: "+62898765432" },
  { name: "Ali Rahman",  phone: "+62856789012" }
]

patients.each do |attrs|
  patient = Patient.find_or_create_by(name: attrs[:name]) do |p|
    p.phone = attrs[:phone]
  end
  puts "  → #{patient.name} (#{patient.id})"
end

puts "\nDone! Use the IDs above in your API requests."
