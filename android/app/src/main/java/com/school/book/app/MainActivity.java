package com.school.book.app;

import android.media.MediaScannerConnection;
import android.os.Build;
import android.os.Bundle;
import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.core.view.WindowCompat;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private static final String MEDIA_SCANNER_CHANNEL = "media_scanner";
    private static final String ANDROID_VERSION_CHANNEL = "android_version";

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);

        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), MEDIA_SCANNER_CHANNEL)
                .setMethodCallHandler((call, result) -> {
                    if (call.method.equals("scanFile")) {
                        String filePath = call.argument("path");
                        if (filePath != null) {
                            MediaScannerConnection.scanFile(this, new String[] { filePath }, null, (path, uri) -> {
                                runOnUiThread(() -> result.success("File scanned: " + path));
                            });
                        } else {
                            result.error("INVALID_ARGUMENT", "File path is null", null);
                        }
                    } else {
                        result.notImplemented();
                    }
                });

        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), ANDROID_VERSION_CHANNEL)
                .setMethodCallHandler((call, result) -> {
                    if (call.method.equals("getSDKInt")) {
                        result.success(Build.VERSION.SDK_INT);
                    } else {
                        result.notImplemented();
                    }
                });
    }

    @Override
    protected void onCreate(@Nullable Bundle savedInstanceState) {
        WindowCompat.setDecorFitsSystemWindows(getWindow(), false);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            getSplashScreen().setOnExitAnimationListener(exitListener -> exitListener.remove());
        }
        super.onCreate(savedInstanceState);
    }
}
