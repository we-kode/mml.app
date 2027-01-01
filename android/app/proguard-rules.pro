-keep class androidx.lifecycle.DefaultLifecycleObserver
# MainActivity reserves slots of the media controls through the media session of audio_service
-keepclassmembers class com.ryanheise.audioservice.AudioService {
    static ** instance;
    ** mediaSession;
}
-keepclassmembers class android.support.v4.media.session.MediaSessionCompat {
    public void setExtras(android.os.Bundle);
}
