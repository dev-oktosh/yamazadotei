import Foundation
import CoreLocation

enum GeoCalculator {

    static func bearing(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
        let lat1 = from.latitude.rad
        let lat2 = to.latitude.rad
        let dLon = (to.longitude - from.longitude).rad
        let y = sin(dLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)
        return (atan2(y, x).deg + 360).truncatingRemainder(dividingBy: 360)
    }

    static func distanceKm(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
        let R = 6371.0
        let dLat = (to.latitude - from.latitude).rad
        let dLon = (to.longitude - from.longitude).rad
        let a = sin(dLat / 2) * sin(dLat / 2)
            + cos(from.latitude.rad) * cos(to.latitude.rad)
            * sin(dLon / 2) * sin(dLon / 2)
        return R * 2 * atan2(sqrt(a), sqrt(1 - a))
    }

    static func angleDiff(_ a: Double, _ b: Double) -> Double {
        var d = abs(a - b)
        if d > 180 { d = 360 - d }
        return d
    }

    // bearing label: 248.3 → "WSW 248°"
    static func cardinalLabel(_ bearing: Double) -> String {
        let dirs = ["N","NNE","NE","ENE","E","ESE","SE","SSE","S","SSW","SW","WSW","W","WNW","NW","NNW"]
        let idx = Int((bearing + 11.25) / 22.5) % 16
        return "\(dirs[idx]) \(Int(bearing))°"
    }

    // great-circle endpoint: from coord, travel distanceKm along bearing
    static func destination(from: CLLocationCoordinate2D, bearing: Double, distanceKm: Double) -> CLLocationCoordinate2D {
        let R = 6371.0
        let d = distanceKm / R
        let brng = bearing.rad
        let lat1 = from.latitude.rad
        let lon1 = from.longitude.rad
        let lat2 = asin(sin(lat1) * cos(d) + cos(lat1) * sin(d) * cos(brng))
        let lon2 = lon1 + atan2(sin(brng) * sin(d) * cos(lat1), cos(d) - sin(lat1) * sin(lat2))
        return CLLocationCoordinate2D(latitude: lat2.deg, longitude: lon2.deg)
    }
}

private extension Double {
    var rad: Double { self * .pi / 180 }
    var deg: Double { self * 180 / .pi }
}
