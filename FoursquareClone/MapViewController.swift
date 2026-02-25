//
//  MapViewController.swift
//  FoursquareClone
//
//  Created by Nigar Bozbaş on 20.02.2026.
//

import UIKit
import MapKit
import ParseCore

class MapViewController: UIViewController, MKMapViewDelegate,CLLocationManagerDelegate {

    @IBOutlet weak var mapView: MKMapView!
    
    var locationManager = CLLocationManager()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        navigationController?.navigationBar.topItem?.rightBarButtonItem = UIBarButtonItem(title: "Save", style: UIBarButtonItem.Style.plain, target: self, action: #selector(saveButtonClicked))
        
        navigationController?.navigationBar.topItem?.leftBarButtonItem = UIBarButtonItem(title: "< Back", style: UIBarButtonItem.Style.plain, target: self, action: #selector(backButtonClicked))
        
        
        mapView.delegate = self
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
        
       
        let mapRecognizer = UILongPressGestureRecognizer(target: self, action: #selector(chooseLocation(mapRecognizer:)))
            mapRecognizer.minimumPressDuration = 2
        
        mapView.addGestureRecognizer(mapRecognizer)
        
    }
    
    @objc func saveButtonClicked(){
        
        let placeModel = PlaceModel.sharedInstance
        
        
        let object = PFObject(className:"Places")
        object["Name"] = placeModel.placeName
        object["Type"] = placeModel.placeType
        object["Atmosphere"] = placeModel.placeAtmosphere
        object["Latitude"] = placeModel.placeLatitude
        object["Longitude"] = placeModel.placeLongitude
        
        if let currentUser = PFUser.current(){
             object["owner"] = currentUser // kullanıcının sadece kendi verisini kaydetmesi ve görmesi  
         }
        
        if let imageData = placeModel.placeImage.jpegData(compressionQuality: 0.5){
            object["Image"] = PFFileObject(name: "Image.jpg", data: imageData)
            
        }
        
        object.saveInBackground { (success , error ) in
            if error != nil {
                let alert = UIAlertController(title: "ERROR", message: error?.localizedDescription, preferredStyle: UIAlertController.Style.alert)
                let okButton = UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil)
                alert.addAction(okButton)
                self.present(alert, animated: true, completion: nil)
                print("error")
            }
            else {
                self.performSegue(withIdentifier: "fromMapVCtoPlacesVC", sender: nil)
            }
        }
    }
    
    @objc func backButtonClicked(){
        
        self.dismiss(animated: true, completion: nil)

    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        
        locationManager.stopUpdatingLocation()
        let location = CLLocationCoordinate2D(latitude: locations[0].coordinate.latitude, longitude: locations[0].coordinate.longitude)
        let span = MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
        let region = MKCoordinateRegion(center: location, span: span)
        mapView.setRegion(region, animated: true)
        
    }
    
    @objc func chooseLocation(mapRecognizer: UIGestureRecognizer){
        
        if mapRecognizer.state == UIGestureRecognizer.State.began {
            
            let touchedPoint = mapRecognizer.location(in: self.mapView)
            let coordinates = self.mapView.convert(touchedPoint, toCoordinateFrom: self.mapView)
            
            let annotation = MKPointAnnotation()
            annotation.coordinate = coordinates
            annotation.title = PlaceModel.sharedInstance.placeName
            annotation.subtitle = PlaceModel.sharedInstance.placeType
            
            self.mapView.addAnnotation(annotation)
            
            PlaceModel.sharedInstance.placeLatitude = String(coordinates.latitude)
            PlaceModel.sharedInstance.placeLongitude = String(coordinates.longitude)
        }
}


}
