import Foundation

struct Mountain: Codable, Identifiable {
    let id: Int
    let name: String
    let kana: String
    let lat: Double
    let lng: Double
    let elev: Int
    let pref: String
    let rank: Int   // 100 = 百名山, 200 = 二百名山, 300 = 三百名山

    var rankLabel: String {
        switch rank {
        case 100: return "百名山"
        case 200: return "二百名山"
        case 300: return "三百名山"
        default:  return "その他"
        }
    }
}

struct MountainList: Codable {
    let mountains: [Mountain]
}
