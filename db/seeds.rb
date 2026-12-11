if !Rails.env.test? && ENV["DEMO_MODE"] == "true"
  password = ENV.fetch("DEMO_PASSWORD")

  User.transaction do
    coordinator = User.find_or_create_by!(email: "maya@example.test") do |user|
      user.assign_attributes(name: "Maya Demir", role: "coordinator", password: password)
    end
    volunteers = [ "Deniz Kaya", "Alex Morgan", "Elif Yılmaz", "Sam Lee", "Robin Park" ].each_with_index.map do |name, index|
      email = %w[deniz alex elif sam robin].fetch(index) + "@example.test"
      User.find_or_create_by!(email: email) do |user|
        user.assign_attributes(name: name, role: "volunteer", password: password)
      end
    end

    examples = [
      [ "pantry", "Food pantry packing", "Gıda kolisi hazırlama", "Northside Community Pantry", "Kuzey Mahallesi Gıda Merkezi", "food", 1, 9, 8, 3 ],
      [ "garden", "Community garden morning", "Topluluk bahçesinde sabah", "Willow Garden", "Söğüt Bahçesi", "outdoors", 2, 10, 5, 2 ],
      [ "welcome", "Welcome desk at the library", "Kütüphanede karşılama masası", "Maple Library", "Akçaağaç Kütüphanesi", "community", 3, 11, 2, 4 ],
      [ "meal", "Community kitchen prep", "Topluluk mutfağında hazırlık", "Market Street Kitchen", "Pazar Sokağı Mutfağı", "food", 4, 13, 6, 2 ],
      [ "cleanup", "Riverside cleanup", "Nehir kıyısı temizliği", "Riverside Park", "Nehir Parkı", "outdoors", 6, 10, 10, 3 ]
    ]
    details = {
      "pantry" => [ "Sort fresh produce and pack grocery boxes for local households. Wear comfortable shoes and check in at the side entrance.", "Taze sebze ve meyveleri ayırıp mahalle sakinleri için gıda kolileri hazırlayın. Rahat ayakkabı giyin ve yan girişte kayıt yaptırın." ],
      "garden" => [ "Water raised beds and prepare seedlings with the garden team.", "Bahçe ekibiyle yükseltilmiş yatakları sulayın ve fideleri hazırlayın." ],
      "welcome" => [ "Greet visitors, hand out event schedules, and direct families to the reading room.", "Ziyaretçileri karşılayın, etkinlik programlarını dağıtın ve aileleri okuma odasına yönlendirin." ],
      "meal" => [ "Help portion ingredients for the neighborhood meal service.", "Mahalle yemek servisi için malzemeleri porsiyonlara ayırın." ],
      "cleanup" => [ "Collect litter with the parks team. Gloves and bags are provided.", "Park ekibiyle atıkları toplayın. Eldiven ve poşetler sağlanır." ]
    }

    examples.each do |key, title, title_tr, location, location_tr, category, day, hour, capacity, signups|
      next if Shift.exists?(demo_key: key)

      date = Time.zone.today + day
      starts_at = Time.zone.local(date.year, date.month, date.day, hour)
      description, description_tr = details.fetch(key)
      shift = coordinator.shifts.create!(
        demo_key: key, title: title, title_tr: title_tr, location: location, location_tr: location_tr,
        description: description, description_tr: description_tr, category: category,
        starts_at: starts_at, ends_at: starts_at + 2.hours, capacity: capacity
      )
      volunteers.rotate(day).first(signups).each { |user| RosterRegistration.join!(shift: shift, user: user) }
    end
  end
end
