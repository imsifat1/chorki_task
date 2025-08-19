package com.example.chorki_task

import android.content.Context
import android.view.View
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

import com.google.android.exoplayer2.ExoPlayer
import com.google.android.exoplayer2.MediaItem
import com.google.android.exoplayer2.ui.PlayerView

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine
            .platformViewsController
            .registry
            .registerViewFactory("NativeVideoView",
                NativeVideoViewFactory(flutterEngine.dartExecutor.binaryMessenger))
    }
}

class NativeVideoViewFactory(private val messenger: BinaryMessenger)
    : PlatformViewFactory(StandardMessageCodec.INSTANCE) {

    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        val params = args as? Map<*, *>
        val url = params?.get("url") as? String ?: ""
        val autoPlay = (params?.get("autoPlay") as? Boolean) ?: false
        return NativeVideoView(context, messenger, viewId, url, autoPlay)
    }
}

class NativeVideoView(
    context: Context,
    messenger: BinaryMessenger,
    viewId: Int,
    url: String,
    autoPlay: Boolean
) : PlatformView, MethodChannel.MethodCallHandler {

    private val playerView: PlayerView = PlayerView(context)
    private val player: ExoPlayer = ExoPlayer.Builder(context).build()
    private val channel = MethodChannel(messenger, "native_video_$viewId")

    init {
        playerView.player = player
        if (url.isNotEmpty()) {
            val mediaItem = MediaItem.fromUri(url)
            player.setMediaItem(mediaItem)
            player.prepare()
            if (autoPlay) player.play()
        }
        channel.setMethodCallHandler(this)
    }

    override fun getView(): View = playerView

    override fun dispose() {
        channel.setMethodCallHandler(null)
        player.release()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "play" -> {
                player.play()
                result.success(null)
            }
            "pause" -> {
                player.pause()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }
}
