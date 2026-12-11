module ApplicationHelper
  def icon(name)
    render "shared/icon", name: name
  end

  def switch_language(locale)
    parts = request.path.split("/")
    if %w[en tr].include?(parts[1])
      parts[1] = locale
    else
      parts.insert(1, locale)
    end
    path = parts.join("/")
    if request.post?
      return sign_in_path(locale: locale) if controller_name == "sessions"
      return new_shift_path(locale: locale) if controller_name == "shifts" && action_name == "create"
    end
    request.query_string.present? ? "#{path}?#{request.query_string}" : path
  end

  def initial_letters(name)
    name.split.first(2).map { |part| part[0] }.join.upcase
  end

  def shift_time(shift)
    start = l(shift.starts_at, format: :roster_time)
    end_time = l(shift.ends_at, format: :roster_time)
    if shift.starts_at.to_date == shift.ends_at.to_date
      "#{start}–#{end_time}"
    else
      "#{start}–#{l(shift.ends_at, format: :roster_full)}"
    end
  end
end
