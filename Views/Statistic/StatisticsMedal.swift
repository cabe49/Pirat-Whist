func medal(for place: Int) -> String {
    switch place {
    case 1: "🥇"
    case 2: "🥈"
    case 3: "🥉"
    default: "\(place)."
    }
}
