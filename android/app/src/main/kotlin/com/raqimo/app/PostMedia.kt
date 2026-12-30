package com.raqimo.app

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.ImageDecoder
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.annotation.OptIn
import androidx.media3.common.MediaItem
import androidx.media3.common.MimeTypes
import androidx.media3.common.util.UnstableApi
import androidx.media3.effect.Presentation
import androidx.media3.transformer.Composition
import androidx.media3.transformer.DefaultEncoderFactory
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.EditedMediaItemSequence
import androidx.media3.transformer.Effects
import androidx.media3.transformer.ExportException
import androidx.media3.transformer.ExportResult
import androidx.media3.transformer.ProgressHolder
import androidx.media3.transformer.Transformer
import androidx.media3.transformer.VideoEncoderSettings
import androidx.work.Constraints
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.OutOfQuotaPolicy
import androidx.work.WorkInfo
import androidx.work.WorkManager
import androidx.work.workDataOf
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.nio.ByteBuffer
import java.util.UUID
import java.util.concurrent.Executors

/**
 * Gets a picture or a video ready for Facebook and Instagram and uploads it
 * (see lib/features/posts/data/post_media_device.dart). [UploadWorker] sends the
 * file, so the upload goes on while the phone is locked.
 */
@OptIn(UnstableApi::class)
class PostMedia(private val activity: FlutterActivity) {
    private data class Look(val seconds: Double, val width: Int, val height: Int, val bytes: Long)

    private val main = Handler(Looper.getMainLooper())
    private val background = Executors.newSingleThreadExecutor()
    private var channel: MethodChannel? = null
    private var export: Transformer? = null
    private var exporting: MethodChannel.Result? = null

    fun listen(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, "raqimo/media").apply {
            setMethodCallHandler { call, result ->
                val path = call.argument<String>("path").orEmpty()
                when (call.method) {
                    "look" -> later(result) {
                        val v = look(path)
                        mapOf("path" to path, "seconds" to v.seconds, "width" to v.width, "height" to v.height, "bytes" to v.bytes)
                    }
                    "frame" -> later(result) { frame(path, call.argument<Double>("at") ?: 0.0) }
                    "jpeg" -> later(result) { jpeg(call.argument<ByteArray>("bytes")!!) }
                    "prepare" -> prepare(
                        path, call.argument<Double>("from") ?: 0.0, call.argument<Double>("seconds") ?: 0.0,
                        call.argument<Number>("limit")?.toLong() ?: 0L, result,
                    )
                    "upload" -> upload(
                        path, call.argument<String>("url").orEmpty(), call.argument<String>("type").orEmpty(),
                        call.argument<String>("title").orEmpty(), result,
                    )
                    "stop" -> stop(result)
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun later(result: MethodChannel.Result, work: () -> Any) = background.execute {
        // OutOfMemoryError too: a phone with little memory can fail on a big picture.
        val out = runCatching(work)
        main.post { out.fold({ result.success(it) }, { result.error("unreadable", null, null) }) }
    }

    private fun <T> read(path: String, work: (MediaMetadataRetriever) -> T): T {
        val r = MediaMetadataRetriever()
        try {
            r.setDataSource(path)
            return work(r)
        } finally {
            r.release()
        }
    }

    private fun look(path: String): Look = read(path) { r ->
        fun number(key: Int) = r.extractMetadata(key)!!.toInt()
        val w = number(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)
        val h = number(MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT)
        // Turned the way a person sees it.
        val turned = (r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION)?.toInt() ?: 0) % 180 != 0
        Look(number(MediaMetadataRetriever.METADATA_KEY_DURATION) / 1000.0, if (turned) h else w, if (turned) w else h, File(path).length())
    }

    private fun frame(path: String, at: Double): ByteArray = read(path) { r ->
        val b = r.getFrameAtTime((at * 1_000_000).toLong(), MediaMetadataRetriever.OPTION_CLOSEST)!!
        pack(b, 1920, 88)
    }

    private fun jpeg(bytes: ByteArray): ByteArray {
        // ImageDecoder turns the picture the way it was taken.
        val b = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            ImageDecoder.decodeBitmap(ImageDecoder.createSource(ByteBuffer.wrap(bytes))) { d, info, _ ->
                d.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
                val k = 1440.0 / maxOf(info.size.width, info.size.height)
                if (k < 1) d.setTargetSize((info.size.width * k).toInt().coerceAtLeast(1), (info.size.height * k).toInt().coerceAtLeast(1))
            }
        } else {
            BitmapFactory.decodeByteArray(bytes, 0, bytes.size)!!
        }
        return pack(b, 1440, 90)
    }

    /** A JPEG on white: a clear background would turn black. */
    private fun pack(b: Bitmap, side: Int, quality: Int): ByteArray {
        val k = minOf(1.0, side.toDouble() / maxOf(b.width, b.height))
        val small = if (k < 1) Bitmap.createScaledBitmap(b, (b.width * k).toInt().coerceAtLeast(1), (b.height * k).toInt().coerceAtLeast(1), true) else b
        val flat = Bitmap.createBitmap(small.width, small.height, Bitmap.Config.ARGB_8888)
        Canvas(flat).apply { drawColor(Color.WHITE); drawBitmap(small, 0f, 0f, null) }
        return ByteArrayOutputStream().also { flat.compress(Bitmap.CompressFormat.JPEG, quality, it) }.toByteArray()
    }

    /**
     * The chosen part as H.264, at most 1080 wide. It is never made shorter to fit: a long part gets a
     * lower quality so that it stays under [limit].
     * Many cheap phones can not write 1080: they try again at 720.
     */
    private fun prepare(path: String, from: Double, seconds: Double, limit: Long, result: MethodChannel.Result) {
        background.execute {
            val whole = runCatching { look(path) }.getOrNull()
            val info = if (whole != null && seconds > 0) whole.copy(seconds = minOf(seconds, whole.seconds - from)) else whole
            main.post {
                if (info == null) return@post result.error("unreadable", null, null)
                stopExport()
                exporting = result
                val folder = File(activity.cacheDir, "post-media").apply { deleteRecursively(); mkdirs() }
                run(path, from, info, limit, 1080, File(folder, "${UUID.randomUUID()}.mp4"))
            }
        }
    }

    private fun run(path: String, from: Double, info: Look, limit: Long, side: Int, out: File) {
        val room = if (limit > 0) (limit * 0.92 * 8 / info.seconds.coerceAtLeast(1.0)).toLong() - 160_000 else Long.MAX_VALUE
        val rate = minOf(if (side == 1080) 8_000_000L else 4_000_000L, room).coerceAtLeast(500_000L).toInt()
        val k = minOf(1.0, side.toDouble() / minOf(info.width, info.height))
        val height = (info.height * k / 2).toInt() * 2
        val clip = MediaItem.ClippingConfiguration.Builder()
            .setStartPositionMs((from * 1000).toLong())
            .setEndPositionMs(((from + info.seconds) * 1000).toLong())
            .build()
        val source = MediaItem.Builder().setUri(Uri.fromFile(File(path))).setClippingConfiguration(clip).build()
        val item = EditedMediaItem.Builder(source)
            .setEffects(Effects(emptyList(), listOf(Presentation.createForHeight(height))))
            .build()
        val video = Composition.Builder(EditedMediaItemSequence.Builder(item).build())
            .setHdrMode(Composition.HDR_MODE_TONE_MAP_HDR_TO_SDR_USING_OPEN_GL)
            .build()
        val t = Transformer.Builder(activity)
            .setVideoMimeType(MimeTypes.VIDEO_H264)
            .setAudioMimeType(MimeTypes.AUDIO_AAC)
            .setEncoderFactory(
                DefaultEncoderFactory.Builder(activity)
                    .setRequestedVideoEncoderSettings(VideoEncoderSettings.Builder().setBitrate(rate).build())
                    .build(),
            )
            .addListener(object : Transformer.Listener {
                override fun onCompleted(composition: Composition, exportResult: ExportResult) = answer { success(out.path) }

                override fun onError(composition: Composition, exportResult: ExportResult, exportException: ExportException) {
                    if (side == 1080) run(path, from, info, limit, 720, out) else answer { error("unreadable", null, null) }
                }
            })
            .build()
        export = t
        t.start(video, out.path)
        watch(t)
    }

    private fun watch(t: Transformer) {
        if (export !== t) return
        val p = ProgressHolder()
        if (t.getProgress(p) == Transformer.PROGRESS_STATE_AVAILABLE) tell("prepare", p.progress / 100.0)
        main.postDelayed({ watch(t) }, 300)
    }

    private fun answer(what: MethodChannel.Result.() -> Unit) {
        export = null
        exporting?.what()
        exporting = null
    }

    private fun stopExport() {
        export?.cancel()
        answer { error("stopped", null, null) }
    }

    private fun upload(path: String, url: String, type: String, title: String, result: MethodChannel.Result) {
        if (!url.startsWith("https://") || !File(path).exists()) return result.error("failed", null, null)
        val work = OneTimeWorkRequestBuilder<UploadWorker>()
            .setInputData(workDataOf("path" to path, "url" to url, "type" to type, "title" to title))
            .setConstraints(Constraints.Builder().setRequiredNetworkType(NetworkType.CONNECTED).build())
            .setExpedited(OutOfQuotaPolicy.RUN_AS_NON_EXPEDITED_WORK_REQUEST)
            .build()
        val manager = WorkManager.getInstance(activity)
        manager.enqueueUniqueWork(NAME, ExistingWorkPolicy.REPLACE, work)
        val state = manager.getWorkInfoByIdLiveData(work.id)
        state.observe(activity, object : androidx.lifecycle.Observer<WorkInfo?> {
            override fun onChanged(value: WorkInfo?) {
                if (value == null) return
                if (!value.state.isFinished) return tell("upload", value.progress.getDouble("part", 0.0))
                state.removeObserver(this)
                when (value.state) {
                    WorkInfo.State.SUCCEEDED -> result.success(null)
                    WorkInfo.State.CANCELLED -> result.error("stopped", null, null)
                    else -> result.error(value.outputData.getString("why") ?: "failed", null, null)
                }
            }
        })
    }

    private fun stop(result: MethodChannel.Result) {
        stopExport()
        WorkManager.getInstance(activity).cancelUniqueWork(NAME)
        result.success(null)
    }

    private fun tell(work: String, part: Double) {
        channel?.invokeMethod("part", mapOf("work" to work, "part" to part))
    }

    private companion object {
        const val NAME = "post-upload"
    }
}
