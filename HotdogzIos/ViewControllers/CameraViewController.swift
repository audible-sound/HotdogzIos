//
//  CameraViewController.swift
//  HotdogzIos
//
//  Created by Siegle Audy wallace on 22/07/25.
//

import UIKit
import AVFoundation

class CameraViewController: UIViewController, AVCapturePhotoCaptureDelegate {
    private let titleLabel = UILabel()
    private let cameraPreview = UIView()
    private let cameraButton = CameraButton(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
    private let captureSession = AVCaptureSession()
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var photoOutput: AVCapturePhotoOutput!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBlue
                
        setupTitleLabel()
        setupCameraButton()
        setupCameraPreview()
        
        requestCameraPermission()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = cameraPreview.bounds
    }
        
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
        DispatchQueue.global(qos: .userInitiated).async {
            if !(self.captureSession.isRunning) {
                self.captureSession.startRunning()
            }
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        DispatchQueue.global(qos: .userInitiated).async {
            if self.captureSession.isRunning {
                self.captureSession.stopRunning()
            }
        }
    }
    
    private func setupTitleLabel() {
        view.addSubview(titleLabel)
        titleLabel.text = "HotDogz"
        titleLabel.font = UIFont(name: "Noteworthy-Bold", size: 32)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
        
    }
    
    private func setupCameraPreview() {
        view.addSubview(cameraPreview)
        cameraPreview.backgroundColor = .black
        cameraPreview.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            cameraPreview.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            cameraPreview.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            cameraPreview.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            cameraPreview.bottomAnchor.constraint(equalTo: cameraButton.topAnchor, constant: -20)
        ])
    }
    
    private func setupCameraButton() {
        view.addSubview(cameraButton)
        cameraButton.addTarget(self, action: #selector(cameraButtonAction), for: [.touchUpInside, .touchDragExit, .touchCancel])
        cameraButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            cameraButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            cameraButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            cameraButton.widthAnchor.constraint(equalToConstant: 80),
            cameraButton.heightAnchor.constraint(equalToConstant: 80)
        ])
    }
    
    private func requestCameraPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configureCameraSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted {
                        self.configureCameraSession()
                    } else {
                        self.showPermissionDeniedAlert()
                    }
                }
            }
        case .denied, .restricted:
            showPermissionDeniedAlert()
        @unknown default:
            break
        }
    }
    
    private func configureCameraSession() {
        captureSession.sessionPreset = .photo
        let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera,
                                                  for: .video,
                                                  position: .back)
        // Connect camera
        guard
            let videoDevice = videoDevice,
            let deviceInput = try? AVCaptureDeviceInput(device: videoDevice),
            captureSession.canAddInput(deviceInput)
            else { return }
        
        captureSession.addInput(deviceInput)
        
        // Configure output
        photoOutput = AVCapturePhotoOutput()
        if captureSession.canAddOutput(photoOutput) {
            captureSession.addOutput(photoOutput)
        } else { return }
        
        // Add preview layer to view
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        guard let previewLayer = previewLayer else { return }
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = cameraPreview.bounds
        cameraPreview.layer.addSublayer(previewLayer)
    
        DispatchQueue.global(qos: .userInitiated).async {
            self.captureSession.startRunning()
        }
    }
    
    private func showPermissionDeniedAlert() {
        let alert = UIAlertController(
            title: "Camera Permission Denied",
            message: "Please enable camera access in Settings to use this feature.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: "Open Settings", style: .default, handler: { _ in
            if let settingsURL = URL(string: UIApplication.openSettingsURLString),
               UIApplication.shared.canOpenURL(settingsURL) {
                UIApplication.shared.open(settingsURL)
            }
        }))
        
        present(alert, animated: true)
    }
    
    @objc private func cameraButtonAction() {
        let settings = AVCapturePhotoSettings()
        guard
            let photoOutput = photoOutput
        else { return }
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
    
    func photoOutput(_ output: AVCapturePhotoOutput,
                     didFinishProcessingPhoto photo: AVCapturePhoto,
                     error: Error?) {
        guard
            let imageData = photo.fileDataRepresentation()
        else { return }
        
        captureSession.stopRunning()
        
        // Redirect to results view
        guard
            let image = UIImage(data: imageData)
        else { return }
        let resultView = ResultViewController(image: image)
        navigationController?.pushViewController(resultView, animated: true )
    }
}
