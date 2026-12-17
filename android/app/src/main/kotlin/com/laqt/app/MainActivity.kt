package com.laqt.app

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity: FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        println("DEBUG_CHECK: تم الوصول إلى نقطة الفحص في MainActivity")
    }
}
