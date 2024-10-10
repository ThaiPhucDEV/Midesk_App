package mitek.midesk.omi.build;

import android.app.KeyguardManager;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.PowerManager;
import android.util.Log;

import androidx.annotation.NonNull;
import com.google.firebase.messaging.FirebaseMessagingService;
import com.google.firebase.messaging.RemoteMessage;

import io.flutter.plugins.firebase.messaging.FlutterFirebaseMessagingBackgroundService;

public class FCMService extends FirebaseMessagingService {

    @Override
    public void onMessageReceived(@NonNull RemoteMessage remoteMessage) {
        super.onMessageReceived(remoteMessage);
        Log.i("flutter-native", "RemoteMessage: "+remoteMessage.getData());
        String type = remoteMessage.getData().get("type");
        if(type != null){
            SharedPreferences sharedPreferences = getSharedPreferences("FlutterSharedPreferences",MODE_PRIVATE);
            SharedPreferences.Editor editor = sharedPreferences.edit();
            if(type.equals("incoming")) {
                boolean isTurnOffScreen = isDeviceLocked(getApplicationContext());
                editor.putBoolean("flutter.isIncomingFromFCM",true);
                editor.putString("flutter.prevCallNum",remoteMessage.getData().get("call-num"));
                editor.putString("flutter.prevDisplayName",remoteMessage.getData().get("call-num"));
                editor.apply();
                if(!isTurnOffScreen && sharedPreferences.getBoolean("flutter.isAllowLaunchApp",false)){
                    editor.putBoolean("flutter.isLaunchedApp",true);
                    editor.apply();
                    Intent intent1 = new Intent(this,MainActivity.class);
                    intent1.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                    startActivity(intent1);
                }
            }
            if(type.equals("endcall")){
                editor.putBoolean("flutter.isLaunchedApp",false);
                editor.putBoolean("flutter.isIncomingFromFCM",false);
                editor.apply();
                Intent onBackgroundMessageIntent =
                        new Intent(getBaseContext(), FlutterFirebaseMessagingBackgroundService.class);
                onBackgroundMessageIntent.putExtra(
                        "notification", remoteMessage);
                FlutterFirebaseMessagingBackgroundService.enqueueMessageProcessing(
                        getBaseContext(), onBackgroundMessageIntent);
            }
        }
    }

    public static boolean isDeviceLocked(Context context) {
        KeyguardManager keyguardManager = (KeyguardManager) context.getSystemService(Context.KEYGUARD_SERVICE);
        if (keyguardManager == null) {
            return false;
        }
        boolean inKeyguardRestrictedInputMode = keyguardManager.inKeyguardRestrictedInputMode();
        boolean isLocked;
        if (inKeyguardRestrictedInputMode) {
            isLocked = true;
        } else {
            PowerManager powerManager = (PowerManager) context.getSystemService(Context.POWER_SERVICE);
            if (powerManager == null) {
                isLocked = false;
            } else {
                isLocked = !powerManager.isInteractive();
            }
        }

        return isLocked;
    }
}
