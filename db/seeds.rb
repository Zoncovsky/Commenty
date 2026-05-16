[ "lebron", "jordan", "kobe" ].each do |name|
  User.find_or_create_by!(email: "#{name}@example.com") do |u|
    u.username = name
    u.password = "password"
  end
end
