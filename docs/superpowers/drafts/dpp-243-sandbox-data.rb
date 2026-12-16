abort 'Réservé à la sandbox et au développement' unless Rails.env.sandbox? || Rails.env.development?

verifier = User.find_by!(email: 'verificateur-wallet@yopmail.com')
applicant = User.find_by!(email: 'dem-commune@yopmail.com')

business_days_ago = lambda do |count|
  date = Date.current
  remaining = count
  while remaining.positive?
    date -= 1
    remaining -= 1 if FrenchBusinessCalendar.business_day?(date)
  end
  date.in_time_zone.change(hour: 10)
end

cases = {
  'dans les délais (soumise il y a 1 jour ouvré)' => 1,
  'avertissement (4 jours ouvrés)' => 4,
  'dernier jour (5 jours ouvrés)' => 5,
  'dépassée (6 jours ouvrés)' => 6,
}

organizations = Organization.order(:id).limit(cases.size).to_a

cases.zip(organizations).each do |(label, days), organization|
  request = AuthorizationRequest::RegistreWallet.new(
    form_uid: 'registre-wallet', applicant:, organization:, state: 'submitted', last_submitted_at: business_days_ago.call(days)
  )
  request.save!(validate: false)

  puts "#{request.decorate.formatted_id} · #{organization.name} · #{label}"
end

puts "Compte de recette : #{verifier.email}"
