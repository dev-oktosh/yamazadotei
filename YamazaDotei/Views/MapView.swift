import SwiftUI
import MapKit
import CoreLocation

// MARK: - Bearing overlay (smooth real-time update without flicker)

final class BearingOverlay: NSObject, MKOverlay {
    var coordinate: CLLocationCoordinate2D
    var boundingMapRect: MKMapRect = .world
    var heading: Double = 0
    var userCoordinate: CLLocationCoordinate2D

    init(at coord: CLLocationCoordinate2D) {
        self.userCoordinate = coord
        self.coordinate = coord
    }
}

final class BearingRenderer: MKOverlayRenderer {
    override func draw(_ mapRect: MKMapRect, zoomScale: MKZoomScale, in ctx: CGContext) {
        guard let ol = overlay as? BearingOverlay else { return }
        let end = GeoCalculator.destination(from: ol.userCoordinate, bearing: ol.heading, distanceKm: 600)
        let p1 = point(for: MKMapPoint(ol.userCoordinate))
        let p2 = point(for: MKMapPoint(end))
        ctx.setStrokeColor(UIColor.systemOrange.cgColor)
        ctx.setLineWidth(3.0 / zoomScale)
        ctx.setLineCap(.round)
        ctx.setAlpha(0.9)
        ctx.beginPath()
        ctx.move(to: p1)
        ctx.addLine(to: p2)
        ctx.strokePath()
    }
}

// MARK: - Mountain annotation

final class MountainAnnotation: NSObject, MKAnnotation {
    let mountain: Mountain
    var isCandidate: Bool
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: mountain.lat, longitude: mountain.lng)
    }
    var title: String? { mountain.name }

    init(_ mountain: Mountain, isCandidate: Bool = false) {
        self.mountain = mountain
        self.isCandidate = isCandidate
    }
}

final class MountainAnnotationView: MKAnnotationView {
    static let reuseID = "mountain"

    override init(annotation: MKAnnotation?, reuseIdentifier: String?) {
        super.init(annotation: annotation, reuseIdentifier: reuseIdentifier)
        frame = CGRect(x: 0, y: 0, width: 18, height: 18)
        backgroundColor = .clear
        canShowCallout = false
    }
    required init?(coder: NSCoder) { fatalError() }

    override func draw(_ rect: CGRect) {
        guard let ann = annotation as? MountainAnnotation else { return }
        let candidate = ann.isCandidate
        let size: CGFloat = candidate ? 14 : 8
        let inset = (rect.width - size) / 2
        let dotRect = rect.insetBy(dx: inset, dy: inset)
        let path = UIBezierPath(ovalIn: dotRect)
        (candidate ? UIColor.systemRed : UIColor.systemGray.withAlphaComponent(0.55)).setFill()
        path.fill()
        if candidate {
            UIColor.white.setStroke()
            path.lineWidth = 1.5
            path.stroke()
        }
    }
}

// MARK: - MapView

struct MapView: UIViewRepresentable {
    let userCoordinate: CLLocationCoordinate2D?
    let heading: Double
    let mountains: [Mountain]
    let candidates: Set<Int>
    var focusCoordinate: CLLocationCoordinate2D?
    var onTapMountain: ((MountainCandidate) -> Void)?

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.showsUserLocation = true
        map.showsCompass = false
        map.showsScale = true
        map.mapType = .standard
        map.register(MountainAnnotationView.self,
                     forAnnotationViewWithReuseIdentifier: MountainAnnotationView.reuseID)
        // add all 300 mountains at once (done once)
        map.addAnnotations(mountains.map { MountainAnnotation($0) })
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        let c = context.coordinator

        // center on first GPS fix (100 km radius view)
        if let coord = userCoordinate, !c.hasCentered {
            map.setRegion(
                MKCoordinateRegion(center: coord,
                                   latitudinalMeters: 200_000,
                                   longitudinalMeters: 200_000),
                animated: false)
            c.hasCentered = true
        }

        // pan to focused mountain (fires once per focus change)
        if let focus = focusCoordinate,
           !c.isSameCoord(focus, c.lastFocusCoordinate) {
            map.setCenter(focus, animated: true)
            c.lastFocusCoordinate = focus
        }

        // update bearing line (no remove/re-add: mutate + setNeedsDisplay)
        if let coord = userCoordinate {
            if let ol = c.bearingOverlay {
                ol.userCoordinate = coord
                ol.heading = heading
                c.bearingRenderer?.setNeedsDisplay()
            } else {
                let ol = BearingOverlay(at: coord)
                ol.heading = heading
                map.addOverlay(ol, level: .aboveRoads)
                c.bearingOverlay = ol
            }
        }

        // update candidate state (only changed annotations)
        for ann in map.annotations.compactMap({ $0 as? MountainAnnotation }) {
            let should = candidates.contains(ann.mountain.id)
            if ann.isCandidate != should {
                ann.isCandidate = should
                (map.view(for: ann) as? MountainAnnotationView)?.setNeedsDisplay()
            }
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    // MARK: Coordinator

    final class Coordinator: NSObject, MKMapViewDelegate {
        let parent: MapView
        var hasCentered = false
        var lastFocusCoordinate: CLLocationCoordinate2D?
        var bearingOverlay: BearingOverlay?
        var bearingRenderer: BearingRenderer?

        init(parent: MapView) { self.parent = parent }

        func isSameCoord(_ a: CLLocationCoordinate2D, _ b: CLLocationCoordinate2D?) -> Bool {
            guard let b else { return false }
            return abs(a.latitude - b.latitude) < 1e-7 && abs(a.longitude - b.longitude) < 1e-7
        }

        func mapView(_ map: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard let ann = annotation as? MountainAnnotation else { return nil }
            let view = map.dequeueReusableAnnotationView(
                withIdentifier: MountainAnnotationView.reuseID, for: ann)
            return view
        }

        func mapView(_ map: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let ol = overlay as? BearingOverlay {
                let renderer = BearingRenderer(overlay: ol)
                bearingRenderer = renderer
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        func mapView(_ map: MKMapView, didSelect view: MKAnnotationView) {
            map.deselectAnnotation(view.annotation, animated: false)
            guard let ann = view.annotation as? MountainAnnotation,
                  ann.isCandidate,
                  let userCoord = parent.userCoordinate else { return }
            let coord = CLLocationCoordinate2D(latitude: ann.mountain.lat, longitude: ann.mountain.lng)
            let bearing = GeoCalculator.bearing(from: userCoord, to: coord)
            let dist = GeoCalculator.distanceKm(from: userCoord, to: coord)
            parent.onTapMountain?(MountainCandidate(mountain: ann.mountain, distanceKm: dist, bearing: bearing))
        }
    }
}
