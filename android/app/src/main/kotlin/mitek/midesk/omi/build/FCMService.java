package mitek.midesk.omi.build;

import android.content.Intent;
import androidx.annotation.NonNull;
import androidx.localbroadcastmanager.content.LocalBroadcastManager;
import com.google.firebase.messaging.FirebaseMessagingService;
import com.google.firebase.messaging.RemoteMessage;

public class FCMService extends FirebaseMessagingService {

    @Override
    public void onMessageReceived(@NonNull RemoteMessage remoteMessage) {
        super.onMessageReceived(remoteMessage);
        String type = remoteMessage.getData().get("type");
        if(type != null){
            if(type.equals("endcall")) {
                Intent onMessageIntent = new Intent("io.flutter.plugins.firebase.messaging.NOTIFICATION");
                onMessageIntent.putExtra("notification", remoteMessage);
                LocalBroadcastManager.getInstance(getApplicationContext()).sendBroadcast(onMessageIntent);
            }
        }
    }
}
