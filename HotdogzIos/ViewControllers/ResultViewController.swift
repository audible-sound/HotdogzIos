//
//  ResultViewController.swift
//  HotdogzIos
//
//  Created by Siegle Audy wallace on 24/07/25.
//
import UIKit

class ResultViewController: UIViewController {
    private let image: UIImage
    private let resultView = UIView()
    private var spinner = UIActivityIndicatorView(style: .large)
    private let imageView = UIImageView()
    private let resultLabel = UILabel()
    private var predictionTask: DispatchWorkItem?
    private var isViewVisible = true
    
    init(image: UIImage) {
        self.image = image
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        self.image = UIImage()
        super.init(coder: coder)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBlue
        self.title = "HotDogz"
        setupImageView()
        setupResultView()
        performPrediction()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // Customise navbar appearance
        navigationController?.navigationBar.titleTextAttributes = [
            .font: UIFont(name: "Noteworthy-Bold", size: 20) ?? UIFont.systemFont(ofSize: 20, weight: .bold),
            .foregroundColor: UIColor.white
        ]
        navigationController?.navigationBar.tintColor = .white
        navigationController?.setNavigationBarHidden(false, animated: true)
        isViewVisible = true
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        // Stop prediction task when view disappears
        isViewVisible = false
        predictionTask?.cancel()
        predictionTask = nil
    }
    
    private func setupImageView() {
        imageView.image = image
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(imageView)
        
        let aspectRatio = image.size.height / image.size.width
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor, multiplier: aspectRatio)
        ])
    }
    
    private func setupResultView() {
        view.addSubview(resultView)
        resultView.translatesAutoresizingMaskIntoConstraints = false
        
        spinner.color = .white
        spinner.translatesAutoresizingMaskIntoConstraints = false
        
        resultLabel.textColor = .white
        resultLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        resultLabel.textAlignment = .center
        resultLabel.translatesAutoresizingMaskIntoConstraints = false
        resultLabel.isHidden = true
        
        resultView.addSubview(spinner)
        resultView.addSubview(resultLabel)
        
        NSLayoutConstraint.activate([
            resultView.topAnchor.constraint(equalTo: imageView.bottomAnchor),
            resultView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            resultView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.centerXAnchor.constraint(equalTo: resultView.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: resultView.centerYAnchor),
            resultLabel.centerXAnchor.constraint(equalTo: resultView.centerXAnchor),
            resultLabel.centerYAnchor.constraint(equalTo: resultView.centerYAnchor),
        ])
        
        spinner.startAnimating()
    }
    
    private func performPrediction() {
        let workItem = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            
            do {
                let prediction = try HotdogModelHelper.instance.predictHotdog(image: self.image)
                
                DispatchQueue.main.async {
                    guard self.isViewVisible else { return }
                    self.showResult(prediction)
                }
            } catch {
                DispatchQueue.main.async {
                    guard self.isViewVisible else { return }
                    self.showError(error.localizedDescription)
                }
            }
        }
        
        predictionTask = workItem
        DispatchQueue.global(qos: .userInitiated).async(execute: workItem)
    }
    
    private func showResult(_ prediction: String) {
        spinner.stopAnimating()
        spinner.isHidden = true
        
        resultLabel.text = prediction
        resultLabel.isHidden = false
    }
    
    private func showError(_ errorMessage: String) {
        spinner.stopAnimating()
        spinner.isHidden = true
        
        resultLabel.text = "Error: \(errorMessage)"
        resultLabel.textColor = .systemRed
        resultLabel.isHidden = false
    }
}
