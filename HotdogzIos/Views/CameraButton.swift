//
//  CameraButton.swift
//  HotdogzIos
//
//  Created by Siegle Audy wallace on 22/07/25.
//

import UIKit

class CameraButton: UIButton {

    private let outerRing = UIView()
    private let innerCircle = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    private func setupViews() {
        outerRing.isUserInteractionEnabled = false
        outerRing.layer.borderColor = UIColor.white.cgColor
        outerRing.layer.borderWidth = 6
        outerRing.backgroundColor = .clear
        addSubview(outerRing)

        innerCircle.isUserInteractionEnabled = false
        innerCircle.backgroundColor = .white
        addSubview(innerCircle)

        addTarget(self, action: #selector(pressDown), for: .touchDown)
        addTarget(
            self, action: #selector(pressUp), for: [.touchUpInside, .touchDragExit, .touchCancel])
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let size = min(bounds.width, bounds.height)

        outerRing.frame = CGRect(x: 0, y: 0, width: size, height: size)
        outerRing.layer.cornerRadius = size / 2
 
        let innerSize = size * 0.80
        innerCircle.frame = CGRect(
            x: (size - innerSize) / 2,
            y: (size - innerSize) / 2,
            width: innerSize,
            height: innerSize)
        innerCircle.layer.cornerRadius = innerSize / 2
    }

    @objc private func pressDown() {
        animate(scale: 0.9)
    }

    @objc private func pressUp() {
        animate(scale: 1.0)
    }

    private func animate(scale: CGFloat) {
        UIView.animate(
            withDuration: 0.5,
            delay: 0,
            usingSpringWithDamping: 0.6,
            initialSpringVelocity: 0.5,
            options: [.allowUserInteraction],
            animations: {
                self.innerCircle.transform = CGAffineTransform(scaleX: scale, y: scale)
            }, completion: nil)
    }

}
