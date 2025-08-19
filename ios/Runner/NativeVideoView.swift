import Foundation
import Flutter
import UIKit
import AVFoundation
import AVKit

class NativeVideoViewFactory: NSObject, FlutterPlatformViewFactory {
    private let messenger: FlutterBinaryMessenger

    init(messenger: FlutterBinaryMessenger) {
        self.messenger = messenger
        super.init()
    }

    func create(
        withFrame frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?
    ) -> FlutterPlatformView {
        let params = args as? [String: Any]
        let url = params?["url"] as? String ?? ""
        let autoPlay = params?["autoPlay"] as? Bool ?? false
        return NativeVideoView(frame: frame, viewId: viewId, messenger: messenger, url: url, autoPlay: autoPlay)
    }

    func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
        return FlutterStandardMessageCodec.sharedInstance()
    }
}

class NativeVideoView: NSObject, FlutterPlatformView {
    private let container: UIView
    private let player = AVPlayer()
    private let playerLayer = AVPlayerLayer()
    private var channel: FlutterMethodChannel

    init(frame: CGRect, viewId: Int64, messenger: FlutterBinaryMessenger, url: String, autoPlay: Bool) {
        container = UIView(frame: frame)
        channel = FlutterMethodChannel(name: "native_video_\(viewId)", binaryMessenger: messenger)
        super.init()

        playerLayer.player = player
        playerLayer.videoGravity = .resizeAspect
        playerLayer.frame = container.bounds
        container.layer.addSublayer(playerLayer)

        if !url.isEmpty, let u = URL(string: url) {
            let item = AVPlayerItem(url: u)
            player.replaceCurrentItem(with: item)
            if autoPlay {
                player.play()
            }
        }

        channel.setMethodCallHandler { [weak self] call, result in
            guard let self = self else { return }
            switch call.method {
            case "play":
                self.player.play()
                result(nil)
            case "pause":
                self.player.pause()
                result(nil)
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }

    func view() -> UIView {
        // keep layer sized
        container.layoutSubviewsCallback = { [weak self] in
            self?.playerLayer.frame = self?.container.bounds ?? .zero
        }
        return container
    }

    deinit {
        channel.setMethodCallHandler(nil)
    }
}

// Small helper to track layout changes
private var layoutKey: UInt8 = 0
extension UIView {
    typealias LayoutCallback = () -> Void
    var layoutSubviewsCallback: LayoutCallback? {
        get { objc_getAssociatedObject(self, &layoutKey) as? LayoutCallback }
        set { objc_setAssociatedObject(self, &layoutKey, newValue, .OBJC_ASSOCIATION_COPY_NONATOMIC) }
    }
    open override func layoutSubviews() {
        super.layoutSubviews()
        layoutSubviewsCallback?()
    }
}
