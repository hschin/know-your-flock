org = Organisation.find_or_create_by!(name: "Grace Community Church") do |o|
  o.subdomain = "grace"
end

user = User.find_or_create_by!(email: "admin@example.com") do |u|
  u.password = "password"
  u.name = "Admin"
  u.organisation = org
end

VisionProviderConfig.find_or_create_by!(organisation: org) do |c|
  c.provider = :claude
  c.vision_model_name = "claude-sonnet-4-6"
  c.active = true
end

Service.find_or_create_by!(organisation: org, name: "9am Service", service_date: Date.today.beginning_of_week(:sunday))
Service.find_or_create_by!(organisation: org, name: "11am Service", service_date: Date.today.beginning_of_week(:sunday))

puts "Seeded: #{org.name}, user: #{user.email} / password"
