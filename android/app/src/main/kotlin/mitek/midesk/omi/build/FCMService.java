package mitek.midesk.omi.build;

import android.annotation.SuppressLint;
import android.app.KeyguardManager;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Handler;
import android.os.Looper;
import android.os.PowerManager;
import android.util.Log;

import androidx.annotation.NonNull;

import com.google.firebase.messaging.FirebaseMessagingService;
import com.google.firebase.messaging.RemoteMessage;

import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.embedding.engine.FlutterEngineCache;
import io.flutter.plugin.common.MethodChannel;

public class FCMService extends FirebaseMessagingService {

    @Override
    public void onMessageReceived(@NonNull RemoteMessage remoteMessage) {
        super.onMessageReceived(remoteMessage);
        if(remoteMessage.getData().get("type").equals("incoming")) {
            SharedPreferences sharedPreferences = getSharedPreferences("FlutterSharedPreferences",MODE_PRIVATE);
            SharedPreferences.Editor editor = sharedPreferences.edit();
            PowerManager powerManager = (PowerManager) getSystemService(Context.POWER_SERVICE);
            editor.putBoolean("flutter.isIncomingFromFCM",true);
            editor.putString("flutter.prevCallNum",remoteMessage.getData().get("call-num"));
            editor.putString("flutter.prevDisplayName",remoteMessage.getData().get("call-num"));
            editor.putBoolean("flutter.isTurnOffScreen",!powerManager.isInteractive());
            editor.apply();
            Log.d("TAG", "powerManager.isInteractive: "+powerManager.isInteractive());
            if(powerManager.isInteractive() && sharedPreferences.getBoolean("flutter.isAllowLaunchApp",false)){
                editor.putBoolean("flutter.isLaunchedApp",true);
                editor.apply();
                Intent intent1 = new Intent(this,MainActivity.class);
                intent1.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                startActivity(intent1);
            }
        }

    }
}
